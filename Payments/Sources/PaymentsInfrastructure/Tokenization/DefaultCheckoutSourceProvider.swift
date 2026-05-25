import CommonDomain
import Foundation
import PaymentsDomain

/// Routes `CheckoutMethodSelection` to the right tokenization gateway and
/// returns a concrete `CheckoutFundingSource`. Mirrors
/// `DefaultPaymentSourceProvider` for the checkout flow.
public final class DefaultCheckoutSourceProvider: CheckoutSourceProvider, @unchecked Sendable {
    private let cardTokenizer: CardTokenizationGateway
    private let applePayTokenizer: ApplePayTokenizationGateway

    public init(cardTokenizer: CardTokenizationGateway, applePayTokenizer: ApplePayTokenizationGateway) {
        self.cardTokenizer = cardTokenizer
        self.applePayTokenizer = applePayTokenizer
    }

    public func obtain(selection: CheckoutMethodSelection, amount: Amount) async throws -> CheckoutFundingSource {
        switch selection {
        case .newCard(let saveForLater):
            let tokenized = try await cardTokenizer.tokenize()
            return .newCardToken(tokenized.token, save: saveForLater)
        case .newCardWithToken(let token, _, _, let saveForLater):
            return .newCardToken(token, save: saveForLater)
        case .savedCard(let id):
            return .savedCard(id: id)
        case .applePay:
            // `amount` is the client-side `payableTotal` (cart + the fixed
            // 2% client fee). The Apple Pay sheet shows this as the
            // contractual charge, so the client fee rate must always exactly
            // match the backend's. Benign for v1 (single fixed 2% rate on
            // both sides). FOLLOW-UP: if the fee ever becomes
            // backend-derived/variable, re-tokenize against the
            // backend-confirmed amount before presenting the Apple Pay sheet.
            let data = try await applePayTokenizer.authorize(amount: amount)
            return .applePay(data)
        case .wire:
            return .wire
        case .wallet:
            return .wallet
        }
    }

    public func reportProcessingOutcome(
        _ outcome: PaymentProcessingOutcome,
        for selection: CheckoutMethodSelection
    ) async {
        guard case .applePay = selection else { return }
        await applePayTokenizer.reportOutcome(outcome)
    }
}
