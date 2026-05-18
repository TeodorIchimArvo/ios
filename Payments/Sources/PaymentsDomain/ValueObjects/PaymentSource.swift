import Foundation

/// Concrete payment source produced after the user's selection has been
/// resolved to a usable artefact (token / saved-card id / Apple Pay payload).
public enum PaymentSource: Hashable, Sendable {
    case newCardToken(CardToken, save: Bool)
    case savedCard(id: UUID)
    case applePay(ApplePayTokenData)
    case wire
}
