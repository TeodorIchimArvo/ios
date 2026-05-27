import Foundation

/// Milestones come in four escalating tiers per category. The raw value is
/// the backend tier number; `displayName` is what the UI shows on chips
/// and badges.
public enum MilestoneTier: Int, Hashable, Sendable, CaseIterable {
    /// The first and easiest tier.
    case tier1 = 1
    /// The second tier.
    case tier2 = 2
    /// The third tier.
    case tier3 = 3
    /// The fourth and hardest tier.
    case tier4 = 4

    /// The label shown on tier chips and badges (e.g. "Tier 2").
    public var displayName: String { "Tier \(rawValue)" }
}
