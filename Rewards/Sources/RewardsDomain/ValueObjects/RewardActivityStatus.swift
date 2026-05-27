import Foundation

/// Display status for a single rewards-activity row. Maps 1:1 to the
/// `StatusPill` variants in DesignSystem.
public enum RewardActivityStatus: String, Hashable, Sendable {
    /// The event is awaiting settlement.
    case pending
    /// The event has settled successfully.
    case completed
    /// The event reversed a prior reward.
    case refunded
    /// The reward was applied towards an investment.
    case funded
}
