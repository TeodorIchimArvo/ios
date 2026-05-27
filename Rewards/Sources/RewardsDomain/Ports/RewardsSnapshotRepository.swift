import Foundation

/// Provides the authenticated user's rewards snapshot — the aggregated
/// view of balance + next milestones + active referral code that the
/// Rewards screen renders. Backed by one `GET /rewards/me` call.
public protocol RewardsSnapshotRepository: Sendable {

    /// Fetches the user's current rewards snapshot.
    /// - Returns: The user's balance, next milestones, and referral code.
    /// - Throws: An error if the snapshot cannot be loaded.
    func snapshot() async throws -> RewardsSnapshot
}
