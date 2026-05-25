import Foundation

/// Single source of truth for formatting monetary amounts across the app.
///
/// Universal formatting rules, applied identically regardless of device
/// locale:
/// - thousands are grouped with commas (`,`)
/// - decimals are separated with a dot (`.`)
/// - there are no spaces inside the amount
///
/// Lives in `CommonDomain` so every layer formats money one way — the Arvo
/// app, the DesignSystem `CurrencyText` component, and feature packages all
/// route through here instead of allocating their own `NumberFormatter`.
/// The currency symbol is the caller's responsibility.
public enum AmountFormatter {
    // MARK: - Public Methods

    /// Whole major units, grouped — `5,400`. A fractional value is rounded
    /// away; use for amounts that are whole by construction (the AED wallet
    /// and checkout values).
    public static func major(_ amount: Amount) -> String {
        string(from: amount.majorUnitsValue, using: wholeUnits)
    }

    /// A major-unit value, grouped, with up to two decimal places — the
    /// fractional part is dropped when the value is whole (`1,234` /
    /// `1,234.5`). Use when the amount may carry fils / cents.
    public static func grouped(majorUnits value: Double) -> String {
        string(from: value, using: upToTwoDecimals)
    }

    // MARK: - Private Methods

    private static func string(from value: Double, using formatter: NumberFormatter) -> String {
        formatter.string(from: NSNumber(value: value)) ?? String(Int(value))
    }

    private static func makeFormatter(maximumFractionDigits: Int) -> NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = true
        formatter.groupingSeparator = ","
        formatter.decimalSeparator = "."
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = maximumFractionDigits
        return formatter
    }

    // MARK: - Properties

    private static let wholeUnits = makeFormatter(maximumFractionDigits: 0)
    private static let upToTwoDecimals = makeFormatter(maximumFractionDigits: 2)
}
