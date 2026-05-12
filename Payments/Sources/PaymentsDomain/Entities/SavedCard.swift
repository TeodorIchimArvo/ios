import Foundation

public enum SavedCardState: Hashable, Sendable {
    case pending
    case active
    case failed
    case deleted
}

/// Display-friendly projection of a backend saved-card row.
public struct SavedCard: Hashable, Sendable, Identifiable {
    public let id: UUID
    public let state: SavedCardState
    public let brand: CardBrand?
    public let lastFour: String?
    public let expMonth: Int?
    public let expYear: Int?
    public let createdAt: Date

    public init(
        id: UUID,
        state: SavedCardState,
        brand: CardBrand?,
        lastFour: String?,
        expMonth: Int?,
        expYear: Int?,
        createdAt: Date
    ) {
        self.id = id
        self.state = state
        self.brand = brand
        self.lastFour = lastFour
        self.expMonth = expMonth
        self.expYear = expYear
        self.createdAt = createdAt
    }
}
