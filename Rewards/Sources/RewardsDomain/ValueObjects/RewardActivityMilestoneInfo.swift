import Foundation

/// Snapshot of the milestone that triggered a rewards-activity event.
/// Only present on `earned` rows whose reason is `.achievement`.
public struct RewardActivityMilestoneInfo: Sendable, Hashable {

    // MARK: - Properties

    /// The broad achievement category the milestone belongs to.
    public let category: MilestoneCategory

    /// The escalation tier within the category.
    public let tier: MilestoneTier

    /// The display name of the milestone (e.g. "First Investment").
    public let name: String

    // MARK: - Lifecycle

    /// Creates a milestone info snapshot.
    /// - Parameters:
    ///   - category: The achievement category the milestone belongs to.
    ///   - tier: The tier within the category.
    ///   - name: The display name of the milestone.
    public init(
        category: MilestoneCategory,
        tier: MilestoneTier,
        name: String
    ) {
        self.category = category
        self.tier = tier
        self.name = name
    }
}
