import Foundation

/// Retrieves the authenticated user's rewards snapshot.
public protocol GetRewardsSnapshotUseCase: Sendable {

    /// Fetches the user's current rewards snapshot.
    /// - Returns: Balance, next milestones, and referral code.
    /// - Throws: An error if the snapshot cannot be loaded.
    func execute() async throws -> RewardsSnapshot
}

/// Default `GetRewardsSnapshotUseCase` backed by a `RewardsSnapshotRepository`.
public struct DefaultGetRewardsSnapshotUseCase: GetRewardsSnapshotUseCase {

    // MARK: - Properties

    private let repository: RewardsSnapshotRepository

    // MARK: - Lifecycle

    /// Creates the use case.
    /// - Parameter repository: The repository that provides the snapshot.
    public init(repository: RewardsSnapshotRepository) {
        self.repository = repository
    }

    // MARK: - Public Methods

    public func execute() async throws -> RewardsSnapshot {
        try await repository.snapshot()
    }
}
