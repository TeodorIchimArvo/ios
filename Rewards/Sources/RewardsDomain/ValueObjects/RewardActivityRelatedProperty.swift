import Foundation

/// A lightweight snapshot of the property associated with a
/// rewards-activity event (e.g. the property an investment was made in).
/// Carries only the fields needed for the activity detail view; full
/// property data lives in the Properties domain.
public struct RewardActivityRelatedProperty: Sendable, Hashable {

    // MARK: - Properties

    /// The unique identifier of the property.
    public let id: UUID

    /// The display name of the property.
    public let name: String

    /// The number of bedrooms in the property.
    public let bedsCount: Int

    /// The floor area of the property in square metres.
    public let sqMeters: Double

    // MARK: - Lifecycle

    /// Creates a related-property snapshot.
    /// - Parameters:
    ///   - id: The unique identifier of the property.
    ///   - name: The display name of the property.
    ///   - bedsCount: The number of bedrooms.
    ///   - sqMeters: The floor area in square metres.
    public init(
        id: UUID,
        name: String,
        bedsCount: Int,
        sqMeters: Double
    ) {
        self.id = id
        self.name = name
        self.bedsCount = bedsCount
        self.sqMeters = sqMeters
    }
}
