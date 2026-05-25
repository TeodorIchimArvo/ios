import CommonDomain
import Foundation
import PaymentsDomain

/// Routes `PaymentMethodSelection` to the right tokenization gateway and
/// returns a concrete `PaymentSource`. The reusable bridge that every
/// payment context (deposit, checkout, …) consumes.
public final class DefaultPaymentSourceProvider: PaymentSourceProvider, @unchecked Sendable {
    private let cardTokenizer: CardTokenizationGateway
    private let applePayTokenizer: ApplePayTokenizationGateway

    public init(cardTokenizer: CardTokenizationGateway, applePayTokenizer: ApplePayTokenizationGateway) {
        self.cardTokenizer = cardTokenizer
        self.applePayTokenizer = applePayTokenizer
    }

    public func obtain(selection: PaymentMethodSelection, amount: Amount) async throws -> PaymentSource {
        switch selection {
        case .newCard(let saveForLater):
            let tokenized = try await cardTokenizer.tokenize()
            return .newCardToken(tokenized.token, save: saveForLater)
        case .newCardWithToken(let token, _, _, let saveForLater):
            return .newCardToken(token, save: saveForLater)
        case .savedCard(let id):
            return .savedCard(id: id)
        case .applePay:
            let data = try await applePayTokenizer.authorize(amount: amount)
            return .applePay(data)
        case .wire:
            return .wire
        }
    }

    public func reportProcessingOutcome(
        _ outcome: PaymentProcessingOutcome,
        for selection: PaymentMethodSelection
    ) async {
        guard case .applePay = selection else { return }
        await applePayTokenizer.reportOutcome(outcome)
    }
}
