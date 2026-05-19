import Foundation

/// User's choice of how to pay for a checkout. Distinct from
/// `PaymentMethodSelection` (which serves deposit) because checkout adds
/// `.wallet` and the two flows shouldn't share an enum that drifts in scope.
public enum CheckoutMethodSelection: Hashable, Sendable {
    case newCard(saveForLater: Bool)
    /// Card already tokenized by the UI ahead of time. The checkout's
    /// confirm step charges the token without re-rendering the Tap form.
    case newCardWithToken(token: CardToken, brand: CardBrand?, lastFour: String?, saveForLater: Bool)
    case savedCard(id: UUID)
    case applePay
    case wire
    case wallet
}
