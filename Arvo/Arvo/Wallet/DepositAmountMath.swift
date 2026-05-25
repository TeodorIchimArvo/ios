//
//  DepositAmountMath.swift
//  Arvo
//
//  Pure-integer math for the deposit's amount + convenience-fee
//  computation. Keeps `Double` out of the currency path so fractional
//  amounts (e.g. AED 99.99, BHD 0.500) charge exactly without rounding
//  drift. Operates on the project-wide `Amount` value object so the
//  currency travels with the value through every step of the math.
//

import Foundation
import CommonDomain
import PaymentsDomain

enum DepositAmountMath {

    // MARK: - Stored

    /// 2% convenience fee, expressed in basis points (200 bps = 2.00%).
    /// Stored as `Int64` so every step in the minor-unit math stays integer.
    static let convenienceFeeRateBasisPoints: Int64 = 200

    /// Default ISO currency for the wallet today. Centralised so callers
    /// don't sprinkle string literals.
    static let defaultCurrency: String = "AED"

    // MARK: - Computed

    /// Whole-percent representation for UI labels ("2%").
    static var convenienceFeeRatePercent: Int {
        Int(convenienceFeeRateBasisPoints / 100)
    }

    // MARK: - Functions

    /// Parses an amount string into an `Amount` for the given currency.
    /// The fractional-digit count comes from `NumberFormatter(.currency)`
    /// (Apple's locale data), so:
    /// - `parse("123.45", currency: "AED")` → `Amount(12345, "AED")`
    /// - `parse("100",    currency: "JPY")` → `Amount(100,   "JPY")`
    /// - `parse("0.500",  currency: "BHD")` → `Amount(500,   "BHD")`
    ///
    /// Excess fractional digits beyond the currency's precision are
    /// truncated — upstream input formatting is expected to keep the
    /// user within range.
    static func parse(_ amountString: String, currency: String = defaultCurrency) -> Amount {
        let decimals = Amount.decimalPlaces(forCurrency: currency)
        let multiplier = Amount.pow10(decimals)
        let parts = amountString.split(separator: ".", omittingEmptySubsequences: false)
        let whole = Int64(parts.first.map(String.init) ?? "") ?? 0
        var minor = whole * multiplier
        if parts.count >= 2, decimals > 0 {
            let fracDigits = String(parts[1].prefix(decimals))
            let padded = fracDigits.padding(toLength: decimals, withPad: "0", startingAt: 0)
            minor += Int64(padded) ?? 0
        }
        return Amount(minorUnits: minor, currency: currency)
    }

    /// Convenience fee on the given amount, rounded half-up to the nearest
    /// minor unit. Returns an `Amount` in the same currency.
    static func fee(for amount: Amount) -> Amount {
        let feeMinor = (amount.minorUnits * convenienceFeeRateBasisPoints + 5000) / 10000
        return Amount(minorUnits: feeMinor, currency: amount.currency)
    }

    /// Total charge: `entered + fee(entered)` for card payments, just
    /// `entered` for Apple Pay / wire. Currency carries through from the
    /// entered amount.
    static func total(forEntered entered: Amount, includesFee: Bool) -> Amount {
        guard includesFee else { return entered }
        let totalMinor = entered.minorUnits + fee(for: entered).minorUnits
        return Amount(minorUnits: totalMinor, currency: entered.currency)
    }
}
