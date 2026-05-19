import Foundation
import PaymentsDomain

/// Single place for the grouped, whole-major-unit money string used across
/// the wallet / checkout screens (e.g. `5,400`). Replaces the per-view-model
/// copies of the same `NumberFormatter` setup and reuses one cached
/// formatter instead of allocating one per call.
enum AmountFormatter {
    private static let groupedDecimal: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.usesGroupingSeparator = true
        formatter.maximumFractionDigits = 0
        return formatter
    }()

    /// Whole major units, grouped — just the number (`5,400`); the currency
    /// prefix is the caller's / view's responsibility.
    static func major(_ amount: Amount) -> String {
        groupedDecimal.string(from: NSNumber(value: amount.majorUnitsValue))
            ?? String(Int(amount.majorUnitsValue))
    }
}
