//
//  RewardsViewModel.swift
//  Arvo
//
//  Drives the Rewards screen. Three concurrent fetches per load:
//  `/rewards/me` snapshot (balance + active referral code + next
//  milestones), `/rewards/milestones` grid, and one page of
//  `/rewards/transactions`. Runs regardless of KYC status — rewards are
//  available to every user. Pagination + cancellation handling mirrors
//  `WalletViewModel`.
//

import CommonDomain
import Foundation
import Networking
import RewardsDomain

@MainActor
final class RewardsViewModel: RewardsViewModelProtocol {

    // MARK: - Published State

    @Published private(set) var rewardsBalance: Amount = .zero
    @Published private(set) var referralCode: ReferralCode?
    @Published private(set) var activity: [RewardActivityViewItem] = []
    @Published private(set) var nextMilestones: [Milestone] = []
    @Published private(set) var milestonesByCategory: MilestoneCollection = .empty
    @Published private(set) var kycStatus: KYCStatus?
    @Published private(set) var isLoadingInitial: Bool = false
    @Published private(set) var isLoadingMoreActivity: Bool = false
    @Published private(set) var loadError: String?
    /// Error message scoped to the activity fetch only. The activity tab keys
    /// its error card off this so an unrelated balance/referral/milestones
    /// failure does not surface a misleading card in the activity list.
    @Published private(set) var activityLoadError: String?

    @Published var activeTab: RewardsTab = .activity
    @Published var howToEarnSheetVisible: Bool = false
    @Published var comingSoonToastVisible: Bool = false
    @Published var copiedToastVisible: Bool = false

    // MARK: - Derived

    var isVerified: Bool { kycStatus == .verified }
    var hasMoreActivity: Bool { currentActivityPage?.hasMore ?? false }

    // MARK: - Dependencies

    private let getRewardsSnapshot: GetRewardsSnapshotUseCase
    private let listActivity: ListRewardsActivityUseCase
    private let listMilestones: ListMilestonesUseCase
    private let kycStatusProvider: WalletKycStatusProviding
    private let pageSize: Int

    // MARK: - Internal State

    private var currentActivityPage: RewardActivityPage?
    private var loadedActivityIds: Set<String> = []
    private var hasLoadedInitial = false
    private var comingSoonDismissTask: Task<Void, Never>?
    private var copiedToastDismissTask: Task<Void, Never>?

    // MARK: - Initialization

    init(
        getRewardsSnapshot: GetRewardsSnapshotUseCase,
        listActivity: ListRewardsActivityUseCase,
        listMilestones: ListMilestonesUseCase,
        kycStatusProvider: WalletKycStatusProviding,
        pageSize: Int = 6
    ) {
        self.getRewardsSnapshot = getRewardsSnapshot
        self.listActivity = listActivity
        self.listMilestones = listMilestones
        self.kycStatusProvider = kycStatusProvider
        self.pageSize = pageSize
    }

    /// `kycStatusProvider` defaults to `nil` rather than
    /// `DefaultWalletKycStatusProvider()` because parameter default
    /// expressions are evaluated in the caller's isolation context — and
    /// `SWIFT_STRICT_CONCURRENCY = complete` (Swift 5 mode) treats that as
    /// nonisolated regardless of `@MainActor` on the enclosing init.
    /// Constructing the default inside the body keeps that call on
    /// `MainActor` where it belongs. Revisit when the project moves to
    /// Swift 6 or enables the `IsolatedDefaultValues` upcoming feature.
    convenience init(
        composition: RewardsComposition = .shared,
        kycStatusProvider: WalletKycStatusProviding? = nil
    ) {
        self.init(
            getRewardsSnapshot: composition.getRewardsSnapshotUseCase(),
            listActivity: composition.listRewardsActivityUseCase(),
            listMilestones: composition.listMilestonesUseCase(),
            kycStatusProvider: kycStatusProvider ?? DefaultWalletKycStatusProvider()
        )
    }

    // MARK: - Public Methods

    func loadInitial() async {
        guard !hasLoadedInitial else { return }
        isLoadingInitial = true
        defer { isLoadingInitial = false }

        await loadKycStatus()

        await loadRewardsContent()
        // If the surrounding `.task` was cancelled mid-flight (user switched
        // tab during the initial load), the three `async let` fetches inside
        // `loadRewardsContent` swallowed CancellationError and returned nil
        // *without* surfacing an error. Flipping the flag here would lock
        // the screen into an empty state — the next `.task` re-fire would
        // short-circuit at the guard above and only pull-to-refresh would
        // recover. Skip the flip on cancellation so the next entry retries
        // from scratch.
        guard !Task.isCancelled else { return }
        hasLoadedInitial = true
    }

    func loadNextActivityPage() async {
        guard !isLoadingMoreActivity, !isLoadingInitial else { return }
        guard let page = currentActivityPage, page.hasMore else { return }
        isLoadingMoreActivity = true
        defer { isLoadingMoreActivity = false }
        do {
            let next = try await listActivity.execute(limit: pageSize, page: page.page + 1)
            appendActivityPage(next)
        } catch {
            guard !Self.isCancellation(error) else { return }
            logFetchFailure("loadNextActivityPage", error: error)
            activityLoadError = error.localizedDescription
        }
    }

    func refresh() async {
        loadedActivityIds.removeAll()
        activity = []
        currentActivityPage = nil
        loadError = nil
        activityLoadError = nil
        hasLoadedInitial = false
        // Keep the last known `kycStatus`; `loadKycStatus` overwrites only
        // on a successful read so we don't flash the KYC gate on refresh.
        await loadInitial()
    }

    func tappedApplyToInvestment() {
        showComingSoonToast()
    }

    /// Shows the "referral code copied" toast. No-op when no referral code is
    /// available, so the toast never appears with an empty message.
    func handleCopiedReferralCode() {
        guard let code = referralCode, !code.value.isEmpty else { return }
        showCopiedToast()
    }

    func tappedGetVerified(via onboardingManager: OnboardingManager) {
        onboardingManager.startOnboarding(flow: .verification)
    }

    // MARK: - Private Loading

    private func loadKycStatus() async {
        // Only overwrite once a fresh value resolves — keeps the KYC gate
        // from flashing during transient fetch failures.
        if let status = await kycStatusProvider.loadKycStatus() {
            kycStatus = status
        }
    }

    private func loadRewardsContent() async {
        async let snapshotResult = safeFetchSnapshot()
        async let milestonesResult = safeFetchMilestones()
        async let activityResult = safeFetchActivity()

        let (snapshot, milestones, activityPage) = await (
            snapshotResult,
            milestonesResult,
            activityResult
        )

        // The snapshot bundles balance + next milestones + referral code —
        // one `/rewards/me` call instead of three.
        if let snapshot {
            rewardsBalance = snapshot.amount
            nextMilestones = snapshot.nextMilestones
            referralCode = snapshot.referralCode
        }
        if let milestones {
            milestonesByCategory = milestones
        }
        if let activityPage { applyInitialActivity(activityPage) }
    }

    private func safeFetchSnapshot() async -> RewardsSnapshot? {
        do { return try await getRewardsSnapshot.execute() }
        catch { return handleFetchError("snapshot", error: error) }
    }

    private func safeFetchMilestones() async -> MilestoneCollection? {
        do { return try await listMilestones.execute() }
        catch { return handleFetchError("milestones", error: error) }
    }

    private func safeFetchActivity() async -> RewardActivityPage? {
        do { return try await listActivity.execute(limit: pageSize, page: 1) }
        catch { return handleActivityFetchError(error) }
    }

    /// Records a non-activity fetch failure into the shared `loadError`.
    private func handleFetchError<T>(_ label: String, error: Error) -> T? {
        guard !Self.isCancellation(error) else { return nil }
        logFetchFailure("loadInitial.\(label)", error: error)
        loadError = error.localizedDescription
        return nil
    }

    /// Records an activity fetch failure into the dedicated `activityLoadError`
    /// so the activity tab's error card reflects only the activity request.
    private func handleActivityFetchError(_ error: Error) -> RewardActivityPage? {
        guard !Self.isCancellation(error) else { return nil }
        logFetchFailure("loadInitial.activity", error: error)
        activityLoadError = error.localizedDescription
        return nil
    }

    /// Logs a fetch failure to the console in debug builds only.
    private func logFetchFailure(_ label: String, error: Error) {
        #if DEBUG
        print("⚠️ RewardsViewModel.\(label) failed: \(error)")
        #endif
    }

    // MARK: - Pagination Bookkeeping

    private func applyInitialActivity(_ page: RewardActivityPage) {
        activity = page.items.map(RewardActivityViewItem.make(from:))
        loadedActivityIds = Set(page.items.map(\.id))
        currentActivityPage = page
    }

    private func appendActivityPage(_ page: RewardActivityPage) {
        let fresh = page.items.filter { !loadedActivityIds.contains($0.id) }
        activity.append(contentsOf: fresh.map(RewardActivityViewItem.make(from:)))
        fresh.forEach { loadedActivityIds.insert($0.id) }
        currentActivityPage = page
    }

    // MARK: - Toasts

    private func showComingSoonToast() {
        comingSoonDismissTask?.cancel()
        comingSoonToastVisible = true
        comingSoonDismissTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            guard !Task.isCancelled else { return }
            await MainActor.run { self?.comingSoonToastVisible = false }
        }
    }

    private func showCopiedToast() {
        copiedToastDismissTask?.cancel()
        copiedToastVisible = true
        copiedToastDismissTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            guard !Task.isCancelled else { return }
            await MainActor.run { self?.copiedToastVisible = false }
        }
    }

    /// A cancelled view `.task` (or its cancelled `URLSession` request) is
    /// not a real failure — it must not surface an error or latch state.
    private static func isCancellation(_ error: Error) -> Bool {
        if error is CancellationError { return true }
        if let urlError = error as? URLError, urlError.code == .cancelled { return true }
        return false
    }
}
