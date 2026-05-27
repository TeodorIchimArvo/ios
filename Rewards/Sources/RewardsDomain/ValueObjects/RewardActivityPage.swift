import Foundation

/// First-class collection wrapping a single paginated slice of the rewards
/// activity ledger. Mirrors `PaymentsDomain.WalletTransactionPage` so the
/// UI side can paginate both stacks with the same protocol shape. The
/// rewards backend paginates server-side and returns the envelope counts
/// (`page`, `totalPages`, `totalCount`, `limit`) directly; the
/// infrastructure layer is a thin pass-through.
public struct RewardActivityPage: Hashable, Sendable {

    // MARK: - Properties

    /// The activity rows contained in this page.
    public let items: [RewardActivity]
    /// The one-based index of this page.
    public let page: Int
    /// The total number of pages available.
    public let totalPages: Int
    /// The total number of activity rows across all pages.
    public let totalCount: Int
    /// The maximum number of rows per page.
    public let limit: Int

    // MARK: - Lifecycle

    /// Creates a page of rewards activity.
    /// - Parameters:
    ///   - items: The activity rows in this page.
    ///   - page: The one-based page index.
    ///   - totalPages: The total number of pages available.
    ///   - totalCount: The total number of rows across all pages.
    ///   - limit: The maximum number of rows per page.
    public init(
        items: [RewardActivity],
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

    // MARK: - Public Methods

    /// Whether another page of activity is available after this one.
    public var hasMore: Bool { page < totalPages }

    /// Whether this page contains no activity rows.
    public var isEmpty: Bool { items.isEmpty }
}
