import Foundation

/// Project-wide money value — minor units (e.g. AED fils, USD cents)
/// plus an ISO currency code. Use this anywhere the payments stack
/// needs to talk about money. The infrastructure layer maps it to /
/// from the backend's `MoneyValue` DTO at the network boundary.
public struct Amount: Hashable, Sendable {
    public let minorUnits: Int64
    public let currency: String

    public init(minorUnits: Int64, currency: String) {
        self.minorUnits = minorUnits
        self.currency = currency
    }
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
