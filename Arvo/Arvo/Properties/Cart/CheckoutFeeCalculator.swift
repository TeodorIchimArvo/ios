//
//  CheckoutFeeCalculator.swift
//  Arvo
//
//  Client-side estimate of the convenience fee surfaced in the checkout
//  sheet before submission. Backend remains authoritative — the final
//  amount comes back on `CreateCheckoutResponse`.
//

import Foundation
import CommonDomain
import PaymentsDomain

enum CheckoutFeeCalculator {

    /// 2% convenience fee, expressed in basis points (200 bps = 2.00%).
    static let convenienceFeeRateBasisPoints: Int64 = 200

    static var convenienceFeeRatePercent: Int {
        Int(convenienceFeeRateBasisPoints / 100)
    }

    /// Convenience fee on the given amount, rounded half-up to the nearest
    /// minor unit. Returns an `Amount` in the same currency.
    static func fee(for amount: Amount) -> Amount {
        // `+ 5000` is half the 10000 bps denominator: it biases the integer
        // division so the result rounds half-up instead of truncating down.
        let feeMinor = (amount.minorUnits * convenienceFeeRateBasisPoints + 5000) / 10000
        return Amount(minorUnits: feeMinor, currency: amount.currency)
    }
}
