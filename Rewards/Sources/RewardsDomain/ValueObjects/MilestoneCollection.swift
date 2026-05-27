import Foundation

/// First-class collection that groups the flat milestone list returned by
/// the backend into per-category buckets.
///
/// **Why dictionary-backed.** Earlier shapes of this type carried one stored
/// property per `MilestoneCategory` (`propertyCount`, `referrals`,
/// `capitalTier`). Adding a fourth category to the enum was a silent failure
/// mode: the new bucket existed nowhere in the projection and milestones in
/// it were dropped on the floor. The dictionary store keyed by
/// `MilestoneCategory` removes that footgun — any new case in
/// `MilestoneCategory.allCases` flows through to storage automatically.
///
/// The familiar named accessors are preserved as computed forwarders so the
/// UI binding sites stay readable.
public struct MilestoneCollection: Hashable, Sendable {

    // MARK: - Properties

    private let storage: [MilestoneCategory: [Milestone]]

    // MARK: - Lifecycle

    /// Creates a collection from a per-category bucket map. Missing entries
    /// are normalised to empty arrays so callers can pass a partial map and
    /// still get `milestones(in:)` lookups that never return `nil`.
    /// - Parameter byCategory: Tier-sorted milestones keyed by category.
    public init(byCategory: [MilestoneCategory: [Milestone]]) {
        var normalised: [MilestoneCategory: [Milestone]] = [:]
        for category in MilestoneCategory.allCases {
            normalised[category] = byCategory[category] ?? []
        }
        self.storage = normalised
    }

    /// Empty collection — neutral default for loading and error states.
    /// Mirrors `Amount.zero` semantically.
    public static let empty: MilestoneCollection = MilestoneCollection(byCategory: [:])

    // MARK: - Public Methods

    /// Tier-sorted milestones for the given category. Always defined: an
    /// absent bucket is normalised to `[]` at init time.
    /// - Parameter category: The category to look up.
    /// - Returns: The milestones in that bucket, or an empty array.
    public func milestones(in category: MilestoneCategory) -> [Milestone] {
        storage[category] ?? []
    }

    // MARK: - Named accessors (UI ergonomics)

    /// Property-count milestones, tier-sorted ascending.
    public var propertyCount: [Milestone] { milestones(in: .propertyCount) }

    /// Referral milestones, tier-sorted ascending.
    public var referrals: [Milestone] { milestones(in: .referrals) }

    /// Capital-tier milestones, tier-sorted ascending.
    public var capitalTier: [Milestone] { milestones(in: .capitalTier) }
}
