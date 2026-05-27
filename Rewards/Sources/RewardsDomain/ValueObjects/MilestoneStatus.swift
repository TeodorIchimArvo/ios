import Foundation

/// Lifecycle state of an individual milestone. Drives card styling in
/// `ProgressMilestoneCard` — locked tiers render with a dim badge,
/// in-progress tiers fill their progress bar partially, completed tiers
/// fill it fully and swap "Reward" for "Reward Achieved".
public enum MilestoneStatus: String, Hashable, Sendable {
    /// The tier has not been started.
    case locked
    /// The user is working towards the tier.
    case inProgress
    /// The tier is achieved.
    case completed
}
