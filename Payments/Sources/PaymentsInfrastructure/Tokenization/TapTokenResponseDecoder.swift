import Foundation
import PaymentsDomain

/// Decodes the JSON string Tap Card SDK delivers via `onSuccess(data:)`.
/// Only the fields we care about — the bare token id is the contract; the
/// card metadata is informational.
struct TapTokenResponseDecoder {
    struct Decoded {
        let token: CardToken
        let brand: CardBrand?
        let lastFour: String?
        let expMonth: Int?
        let expYear: Int?
    }

    private struct Payload: Decodable {
        let id: String
        let card: Card?

        struct Card: Decodable {
            let brand: String?
            let last_four: String?
            let exp_month: Int?
            let exp_year: Int?
        }
    }

    static func decode(_ json: String) throws -> Decoded {
        guard let data = json.data(using: .utf8) else {
            throw PaymentError.tokenizationFailed(message: "SDK returned non-UTF8 token payload")
        }
        let payload: Payload
        do {
            payload = try JSONDecoder().decode(Payload.self, from: data)
        } catch {
            throw PaymentError.tokenizationFailed(message: "Could not parse token payload: \(error.localizedDescription)")
        }
        return Decoded(
            token: CardToken(raw: payload.id),
            brand: payload.card?.brand.map(CardBrand.init(rawCode:)),
            lastFour: payload.card?.last_four,
            expMonth: payload.card?.exp_month,
            expYear: payload.card?.exp_year
        )
    }
}
