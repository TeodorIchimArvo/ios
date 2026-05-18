import Foundation

/// Tokenization result the PSP returns alongside the opaque token: brand and
/// last four are surfaced so callers can display the card on screens that
/// haven't (or won't) persist it as a `SavedCard`.
public struct TokenizedCard: Hashable, Sendable {
    public let token: CardToken
    public let brand: CardBrand?
    public let lastFour: String?

    public init(token: CardToken, brand: CardBrand?, lastFour: String?) {
        self.token = token
        self.brand = brand
        self.lastFour = lastFour
    }
}
