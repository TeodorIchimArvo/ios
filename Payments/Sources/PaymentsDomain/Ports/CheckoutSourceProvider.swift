import CommonDomain
import Foundation

/// Resolves a `CheckoutMethodSelection` into a concrete `CheckoutFundingSource`
/// by driving the right tokenization gateway (card / Apple Pay) and reporting
/// post-charge outcomes back. Checkout-side counterpart of `PaymentSourceProvider`.
public protocol CheckoutSourceProvider: Sendable {
    func obtain(selection: CheckoutMethodSelection, amount: Amount) async throws -> CheckoutFundingSource

    func reportProcessingOutcome(
        _ outcome: PaymentProcessingOutcome,
        for selection: CheckoutMethodSelection
    ) async
}
