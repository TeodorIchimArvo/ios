import Foundation

/// Resolved funding source for a checkout — what `CheckoutSourceProvider`
/// returns once the user's selection has been tokenized / authorised.
/// Distinct from `PaymentSource` (deposit-side) so the two flows can evolve
/// independently.
public enum CheckoutFundingSource: Hashable, Sendable {
    case newCardToken(CardToken, save: Bool)
    case savedCard(id: UUID)
    case applePay(ApplePayTokenData)
    case wire
    case wallet
}
