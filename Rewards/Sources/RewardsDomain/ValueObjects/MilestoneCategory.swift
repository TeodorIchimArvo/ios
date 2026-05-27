import Foundation

/// The three achievement buckets the rewards programme tracks. Backend
/// surfaces them as the `AchievementCategory` enum (`PROPERTIES_INVESTED`,
/// `REFERRALS`, `CASH_INVESTED`); this domain type uses Swift-idiomatic
/// names and a `backendRaw:` initialiser handles the mapping at the edge.
public enum MilestoneCategory: Hashable, Sendable, CaseIterable {

    /// Milestones tracking the number of properties the user has invested in.
    case propertyCount
    /// Milestones tracking how many users the member has referred.
    case referrals
    /// Milestones tracking the total capital the user has invested.
    case capitalTier

    // MARK: - Lifecycle

    /// Maps a backend `AchievementCategory` token to a domain category.
    /// - Parameter backendRaw: The raw category string from the backend.
    /// - Returns: The matching category, or `nil` for an unrecognised token.
    public init?(backendRaw: String) {
        switch backendRaw {
        case "PROPERTIES_INVESTED": self = .propertyCount
        case "REFERRALS": self = .referrals
        case "CASH_INVESTED": self = .capitalTier
        default: return nil
        }
    }

    // MARK: - Stable seed

    /// Pinned, format-stable string used as input to deterministic id
    /// synthesis (see `MilestoneIdentitySynthesizer`). Must never change —
    /// changing any of these tokens regenerates every previously-issued
    /// `Milestone.id` and breaks SwiftUI list identity. Prefer this over
    /// `String(describing:)`, which is explicitly not guaranteed to be
    /// stable across Swift releases.
    public var stableSeed: String {
        switch self {
        case .propertyCount: return "propertyCount"
        case .referrals: return "referrals"
        case .capitalTier: return "capitalTier"
        }
    }
}
