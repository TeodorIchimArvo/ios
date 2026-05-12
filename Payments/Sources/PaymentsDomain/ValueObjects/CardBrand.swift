import Foundation

public enum CardBrand: Hashable, Sendable {
    case visa
    case mastercard
    case amex
    case mada
    case unknown(String)

    public init(rawCode: String) {
        switch rawCode.uppercased() {
        case "VISA": self = .visa
        case "MASTERCARD", "MASTER_CARD": self = .mastercard
        case "AMERICAN_EXPRESS", "AMEX": self = .amex
        case "MADA": self = .mada
        default: self = .unknown(rawCode)
        }
    }

    public var displayName: String {
        switch self {
        case .visa: return "Visa"
        case .mastercard: return "Mastercard"
        case .amex: return "American Express"
        case .mada: return "Mada"
        case .unknown(let raw): return raw.capitalized
        }
    }
}
