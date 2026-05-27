import Foundation

/// Provides the flat list of milestones for the authenticated user.
public protocol MilestonesRepository: Sendable {

    /// Fetches every milestone across all categories and tiers.
    /// - Returns: The user's milestones in backend order.
    /// - Throws: An error if the milestones cannot be loaded.
    func listMilestones() async throws -> [Milestone]
}
