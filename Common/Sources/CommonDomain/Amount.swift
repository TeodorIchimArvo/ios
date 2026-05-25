import Foundation

/// Project-wide money value — minor units (e.g. AED fils, USD cents)
/// plus an ISO currency code. Use this anywhere a domain layer needs to
/// talk about money. The infrastructure layer maps it to / from the
/// backend's `MoneyValue` DTO at the network boundary.
///
/// Lives in `CommonDomain` so every feature SPM (Payments, Rewards, …)
/// can share a single canonical money type and infrastructure mappers
/// stay trivial (`Amount(minorUnits: dto.minorAmount, currency: dto.currency)`).
public struct Amount: Hashable, Sendable {
    public let minorUnits: Int64
    public let currency: String

    public init(minorUnits: Int64, currency: String) {
        self.minorUnits = minorUnits
        self.currency = currency
    }

    /// Zero-AED constant. Use as a default / placeholder when an `Amount`
    /// is required before the backend value resolves.
    public static let zero = Amount(minorUnits: 0, currency: "AED")
}

// MARK: - Currency-aware conversions

public extension Amount {
    /// Number of fractional digits the currency supports, per Apple's
    /// `NumberFormatter(.currency)` locale data — AED → 2, JPY → 0, BHD
    /// → 3, etc.
    var decimalPlaces: Int { Self.decimalPlaces(forCurrency: currency) }

    /// Minor-to-major conversion as a `Double`. Use only at display
    /// boundaries (`NumberFormatter` etc.); never feed back into the
    /// charge calculation — that stays in `minorUnits`.
    var majorUnitsValue: Double {
        let multiplier = Self.pow10(decimalPlaces)
        return Double(minorUnits) / Double(multiplier)
    }

    /// Looks up the fractional-digit count for an ISO currency code via
    /// `NumberFormatter(.currency)`. Static form so callers parsing an
    /// amount string into a fresh `Amount` can ask without already
    /// having one.
    static func decimalPlaces(forCurrency currency: String) -> Int {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        return formatter.maximumFractionDigits
    }

    /// 10^exponent in `Int64`. Internal helper used by callers that need
    /// to convert minor ↔ major units without `pow(_:_:)` (which is
    /// `Double`-only).
    static func pow10(_ exponent: Int) -> Int64 {
        var result: Int64 = 1
        for _ in 0..<exponent { result *= 10 }
        return result
    }
}
