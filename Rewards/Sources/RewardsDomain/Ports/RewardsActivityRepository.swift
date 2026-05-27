import Foundation

/// Provides paginated access to the rewards activity ledger.
public protocol RewardsActivityRepository: Sendable {

    /// Fetches a single page of rewards activity.
    /// - Parameters:
    ///   - limit: The maximum number of rows per page.
    ///   - page: The one-based page index to fetch.
    /// - Returns: The requested page of activity rows.
    /// - Throws: An error if the page cannot be loaded.
    func list(limit: Int, page: Int) async throws -> RewardActivityPage
}
