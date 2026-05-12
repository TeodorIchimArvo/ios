import Foundation

/// User's choice of how to pay, captured before any tokenization happens.
/// `.newCard` means "show me the card form"; `saveForLater` controls whether
/// the resulting token is persisted as a saved card.
public enum PaymentMethodSelection: Hashable, Sendable {
    case newCard(saveForLater: Bool)
    case savedCard(id: UUID)
    case applePay
}
