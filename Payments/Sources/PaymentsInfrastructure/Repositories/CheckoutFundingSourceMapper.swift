import Foundation
import Networking
import PaymentsDomain

/// Domain `CheckoutFundingSource` → Networking `CheckoutPaymentSource` (request DTO).
/// Named after the domain type so the conversion direction is obvious from the
/// call site.
enum CheckoutFundingSourceMapper {
    static func toRequestBody(_ source: CheckoutFundingSource) -> CheckoutPaymentSource {
        switch source {
        case .newCardToken(let token, let save):
            return .card(tokenId: token.raw, saveCard: save)
        case .savedCard(let id):
            return .savedCard(cardId: id)
        case .applePay(let data):
            return .applePay(tokenData: data.json)
        case .wire:
            return .wire
        case .wallet:
            return .wallet
        }
    }
}
