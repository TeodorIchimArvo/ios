import Foundation

/// First-class collection wrapping a single paginated slice of the wallet
/// ledger. Carries the cursor metadata so callers ask the page itself
/// whether more data exists instead of juggling raw ints.
public struct WalletTransactionPage: Hashable, Sendable {
    public let items: [WalletTransaction]
    public let page: Int
    public let totalPages: Int
    public let totalCount: Int
    public let limit: Int

    public init(
        items: [WalletTransaction],
        page: Int,
        totalPages: Int,
        totalCount: Int,
        limit: Int
    ) {
        self.items = items
        self.page = page
        self.totalPages = totalPages
        self.totalCount = totalCount
        self.limit = limit
    }

    public var hasMore: Bool { page < totalPages }

    public var isEmpty: Bool { items.isEmpty }
}
