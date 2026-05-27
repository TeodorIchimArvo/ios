import CommonDomain
import Foundation

/// One tier of one category in the milestone programme. Identity is a
/// client-synthesised stable id (see the `id` property); equality flows
/// through every field so SwiftUI lists can diff cleanly.
public struct Milestone: Hashable, Sendable, Identifiable {

    // MARK: - Properties

    /// Client-synthesised stable id derived from `(category, tier)` — the
    /// wire payload has no row id, so `MilestoneIdentitySynthesizer`
    /// produces a deterministic UUID that survives refreshes (lets
    /// SwiftUI list identity stay stable across snapshot reloads).
    public let id: UUID
    /// The achievement bucket this milestone belongs to.
    public let category: MilestoneCategory
    /// The escalating tier within the category.
    public let tier: MilestoneTier
    /// The user-facing title shown on the milestone card.
    public let title: String
    /// How far the user is towards completing this milestone.
    public let progress: MilestoneProgress
    /// The reward granted when the milestone is completed.
    public let rewardAmount: Amount
    /// The current lifecycle state of the milestone.
    public let status: MilestoneStatus

    // MARK: - Lifecycle

    /// Creates a milestone.
    /// - Parameters:
    ///   - id: Client-synthesised stable id (see the `id` property).
    ///   - category: The achievement bucket.
    ///   - tier: The tier within the category.
    ///   - title: The user-facing title.
    ///   - progress: The user's progress towards the milestone.
    ///   - rewardAmount: The reward granted on completion.
    ///   - status: The current lifecycle state.
    public init(
        id: UUID,
        category: MilestoneCategory,
        tier: MilestoneTier,
        title: String,
        progress: MilestoneProgress,
        rewardAmount: Amount,
        status: MilestoneStatus
    ) {
        self.id = id
        self.category = category
        self.tier = tier
        self.title = title
        self.progress = progress
        self.rewardAmount = rewardAmount
        self.status = status
    }
}
