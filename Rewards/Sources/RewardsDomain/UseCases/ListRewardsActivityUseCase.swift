import Foundation

/// Retrieves a paginated page of the rewards activity ledger.
public protocol ListRewardsActivityUseCase: Sendable {

    /// Fetches a single page of rewards activity.
    /// - Parameters:
    ///   - limit: The maximum number of rows per page.
    ///   - page: The one-based page index to fetch.
    /// - Returns: The requested page of activity rows.
    /// - Throws: An error if the page cannot be loaded.
    func execute(limit: Int, page: Int) async throws -> RewardActivityPage
}

/// Default `ListRewardsActivityUseCase` backed by a `RewardsActivityRepository`.
public struct DefaultListRewardsActivityUseCase: ListRewardsActivityUseCase {

    // MARK: - Properties

    private let repository: RewardsActivityRepository

    // MARK: - Lifecycle

    /// Creates the use case.
    /// - Parameter repository: The repository that provides activity pages.
    public init(repository: RewardsActivityRepository) {
        self.repository = repository
    }

    // MARK: - Public Methods

    public func execute(limit: Int, page: Int) async throws -> RewardActivityPage {
        try await repository.list(limit: limit, page: page)
    }
}
