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
import DesignSystem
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
    @Published var selectedReward: RewardDetailViewItem?

    // MARK: - Derived

    var isVerified: Bool { kycStatus == .verified }
    var hasMoreActivity: Bool { currentActivityPage?.hasMore ?? false }

    // MARK: - Dependencies

    private let getRewardsSnapshot: GetRewardsSnapshotUseCase
    private let listActivity: ListRewardsActivityUseCase
    private let listMilestones: ListMilestonesUseCase
    private let kycStatusProvider: WalletKycStatusProviding
    private let pageSize: Int
    private let toastPresenter: ToastPresenter
    /// Navigation handler injected at construction. The ViewModel emits
    /// `RewardsAction` intents; the composition root performs the actual
    /// navigation, keeping this type free of SwiftUI navigation types.
    private let onAction: (RewardsAction) -> Void
    private let activityMapper = RewardActivityViewItemMapper()
    private let rewardDetailMapper = RewardDetailViewItemMapper()

    // MARK: - Internal State

    private var currentActivityPage: RewardActivityPage?
    private var loadedActivityIds: Set<String> = []
    private var hasLoadedInitial = false
    /// Full domain entities retained alongside the view-item projections so
    /// tap handling can look up the original `RewardActivity` by id without
    /// an extra network call.
    private var domainActivity: [RewardActivity] = []

    // MARK: - Initialization

    init(
        getRewardsSnapshot: GetRewardsSnapshotUseCase,
        listActivity: ListRewardsActivityUseCase,
        listMilestones: ListMilestonesUseCase,
        kycStatusProvider: WalletKycStatusProviding,
        pageSize: Int = 6,
        toastPresenter: ToastPresenter,
        onAction: @escaping (RewardsAction) -> Void
    ) {
        self.getRewardsSnapshot = getRewardsSnapshot
        self.listActivity = listActivity
        self.listMilestones = listMilestones
        self.kycStatusProvider = kycStatusProvider
        self.pageSize = pageSize
        self.toastPresenter = toastPresenter
        self.onAction = onAction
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
        kycStatusProvider: WalletKycStatusProviding? = nil,
        toastPresenter: ToastPresenter = .shared,
        onAction: @escaping (RewardsAction) -> Void
    ) {
        self.init(
            getRewardsSnapshot: composition.getRewardsSnapshotUseCase(),
            listActivity: composition.listRewardsActivityUseCase(),
            listMilestones: composition.listMilestonesUseCase(),
            kycStatusProvider: kycStatusProvider ?? DefaultWalletKycStatusProvider(),
            toastPresenter: toastPresenter,
            onAction: onAction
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
            guard !error.isTaskCancellation else { return }
            logFetchFailure("loadNextActivityPage", error: error)
            activityLoadError = error.localizedDescription
        }
    }

    func refresh() async {
        loadedActivityIds.removeAll()
        activity = []
        domainActivity = []
        currentActivityPage = nil
        loadError = nil
        activityLoadError = nil
        hasLoadedInitial = false
        // Keep the last known `kycStatus`; `loadKycStatus` overwrites only
        // on a successful read so we don't flash the KYC gate on refresh.
        await loadInitial()
    }

    /// Dispatches the "Code copied" toast via the shared presenter. No-op
    /// when no referral code is available so the toast never appears with
    /// an empty message.
    func handleCopiedReferralCode() {
        guard let code = referralCode, !code.value.isEmpty else { return }
        toastPresenter.show(.success(
            title: NSLocalizedString("rewards.referral.copied", comment: ""),
            message: code.value
        ))
    }

    func tappedGetVerified(via onboardingManager: OnboardingManager) {
        onboardingManager.startOnboarding(flow: .verification)
    }

    /// Sends the user to the property list via the injected navigation handler.
    func tappedApplyToInvestment() {
        onAction(.applyToInvestment)
    }

    /// Routes an activity-row tap to either the detail sheet or an investment
    /// detail navigation push, depending on the row's kind. `.investmentApplied`
    /// rows invoke the injected `onSelectInvestment` navigation action.
    func tappedActivity(item: RewardActivityViewItem) {
        let matched = domainActivity.first { $0.id == item.id }
        guard let domain = matched else { return }

        switch domain.kind {
        case .earned, .refunded, .spent:
            selectedReward = rewardDetailMapper.make(from: domain)
        case .investmentApplied:
            navigateToOrderDetail(for: domain)
        }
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
        guard !error.isTaskCancellation else { return nil }
        logFetchFailure("loadInitial.\(label)", error: error)
        loadError = error.localizedDescription
        return nil
    }

    /// Records an activity fetch failure into the dedicated `activityLoadError`
    /// so the activity tab's error card reflects only the activity request.
    private func handleActivityFetchError(_ error: Error) -> RewardActivityPage? {
        guard !error.isTaskCancellation else { return nil }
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

    // MARK: - Private Helpers

    /// Routes an `.investmentApplied` row to the order-detail screen.
    ///
    /// Investment rows carry the order to open in `orderId` (the value used to
    /// fetch `GET /orders/{orderId}`). `investmentId` is passed alongside so the
    /// detail screen can focus the specific investment within a multi-investment
    /// order. No-op when `orderId` is absent — there is then no order to fetch.
    private func navigateToOrderDetail(for domain: RewardActivity) {
        guard let orderId = domain.orderId else { return }
        onAction(.selectInvestment(orderId: orderId, investmentId: domain.investmentId))
    }

    // MARK: - Pagination Bookkeeping

    private func applyInitialActivity(_ page: RewardActivityPage) {
        domainActivity = page.items
        activity = page.items.map(activityMapper.make(from:))
        loadedActivityIds = Set(page.items.map(\.id))
        currentActivityPage = page
    }

    private func appendActivityPage(_ page: RewardActivityPage) {
        let fresh = page.items.filter { !loadedActivityIds.contains($0.id) }
        domainActivity.append(contentsOf: fresh)
        activity.append(contentsOf: fresh.map(activityMapper.make(from:)))
        fresh.forEach { loadedActivityIds.insert($0.id) }
        currentActivityPage = page
    }
}
