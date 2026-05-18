import Foundation

/// User's choice of how to pay, captured before any tokenization happens.
/// `.newCard` means "show me the card form"; `saveForLater` controls whether
/// the resulting token is persisted as a saved card.
public enum PaymentMethodSelection: Hashable, Sendable {
    case newCard(saveForLater: Bool)
    /// Card already tokenized by the UI ahead of time. The deposit / checkout
    /// confirm step charges the token without re-rendering the Tap form.
    /// Brand + last four travel with the selection so the picker row can
    /// display the card without a backend round-trip.
    case newCardWithToken(token: CardToken, brand: CardBrand?, lastFour: String?, saveForLater: Bool)
    case savedCard(id: UUID)
    case applePay
    case wire
}
