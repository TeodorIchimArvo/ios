//
//  WalletViewModel.swift
//  Arvo
//

import Foundation
import Networking
import PaymentsDomain

@MainActor
final class WalletViewModel: WalletViewModelProtocol {
    @Published private(set) var transactions: [Transaction] = []
    @Published private(set) var isLoadingInitial: Bool = false
    @Published private(set) var isLoadingMore: Bool = false
    @Published private(set) var loadError: String?
    // TODO: wire balance endpoint
    @Published private(set) var balance: Double = 0
    // TODO: wire balance endpoint
    @Published private(set) var rewardsBalance: Double = 0
    @Published private(set) var kycStatus: KYCStatus?

    var isVerified: Bool { kycStatus == .verified }

    /// `true` while the backend reports more pages remain — drives the
    /// "Show More" button visibility in the activity list.
    var hasMoreTransactions: Bool { currentPage?.hasMore ?? false }

    private let listTransactionsUseCase: ListWalletTransactionsUseCase
    private let kycStatusProvider: WalletKycStatusProviding
    private let cardsLoader: WalletCardsLoading
    private let pageSize: Int

    private var currentPage: WalletTransactionPage?
    private var loadedIds: Set<UUID> = []
    private var hasLoadedInitial = false

    init(
        listTransactionsUseCase: ListWalletTransactionsUseCase,
        kycStatusProvider: WalletKycStatusProviding,
        cardsLoader: WalletCardsLoading,
        pageSize: Int = 6
    ) {
        self.listTransactionsUseCase = listTransactionsUseCase
        self.kycStatusProvider = kycStatusProvider
        self.cardsLoader = cardsLoader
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
        composition: PaymentsComposition = .shared,
        kycStatusProvider: WalletKycStatusProviding? = nil,
        cardsLoader: WalletCardsLoading = WalletRepository.shared
    ) {
        self.init(
            listTransactionsUseCase: composition.listWalletTransactionsUseCase(),
            kycStatusProvider: kycStatusProvider ?? DefaultWalletKycStatusProvider(),
            cardsLoader: cardsLoader
        )
    }

    // MARK: - Public Methods

    func loadInitial() async {
        guard !hasLoadedInitial else { return }
        await loadAuxiliaryState()
        isLoadingInitial = true
        defer { isLoadingInitial = false }
        do {
            let page = try await listTransactionsUseCase.execute(limit: pageSize, page: 1)
            applyInitial(page)
            // Latch only on success so a cancelled view-task (tab switch /
            // navigation churn) doesn't permanently block the retry.
            hasLoadedInitial = true
        } catch {
            guard !Self.isCancellation(error) else { return }
            print("⚠️ WalletViewModel.loadInitial failed: \(error)")
            loadError = error.localizedDescription
        }
    }

    /// A cancelled view `.task` (or its cancelled `URLSession` request) is
    /// not a real failure — it must not surface an error or latch state.
    private static func isCancellation(_ error: Error) -> Bool {
        if error is CancellationError { return true }
        if let urlError = error as? URLError, urlError.code == .cancelled { return true }
        return false
    }

    /// KYC status + saved cards load independently of the transactions
    /// request so a transactions failure never hides the KYC gate.
    private func loadAuxiliaryState() async {
        // Only overwrite once a fresh value resolves — keeping the previous
        // status avoids flashing the "Complete KYC" card on every refresh
        // (tab switch / post-deposit / post-checkout) or a transient fetch.
        if let status = await kycStatusProvider.loadKycStatus() {
            kycStatus = status
        }
        await cardsLoader.loadCards()
    }

    func loadNextPage() async {
        guard !isLoadingMore, !isLoadingInitial else { return }
        guard let page = currentPage, page.hasMore else { return }
        isLoadingMore = true
        defer { isLoadingMore = false }
        do {
            let next = try await listTransactionsUseCase.execute(limit: pageSize, page: page.page + 1)
            appendPage(next)
        } catch {
            guard !Self.isCancellation(error) else { return }
            print("⚠️ WalletViewModel.loadNextPage failed: \(error)")
            loadError = error.localizedDescription
        }
    }

    func refresh() async {
        loadedIds.removeAll()
        transactions = []
        loadError = nil
        currentPage = nil
        hasLoadedInitial = false
        // Keep the last known `kycStatus`; `loadAuxiliaryState` refreshes it
        // in place once a new value resolves (no Complete-KYC flash).
        await loadInitial()
    }

    // MARK: - Private Methods

    private func applyInitial(_ page: WalletTransactionPage) {
        transactions = mapItems(page.items)
        loadedIds = Set(page.items.map(\.id))
        currentPage = page
    }

    private func appendPage(_ page: WalletTransactionPage) {
        let fresh = page.items.filter { !loadedIds.contains($0.id) }
        transactions.append(contentsOf: mapItems(fresh))
        fresh.forEach { loadedIds.insert($0.id) }
        currentPage = page
    }

    private func mapItems(_ items: [WalletTransaction]) -> [Transaction] {
        items.map(Transaction.init(domain:))
    }
}
