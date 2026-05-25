#if DEBUG
import CommonDomain
import Foundation
import PaymentsDomain

/// In-memory `CheckoutRepository` for exercising the checkout UI without a
/// backend. Reserves a fake order with a 10-minute expiry and resolves every
/// submission to a terminal state (wire → wire instructions, everything else
/// → completed). DEBUG-only.
public actor MockCheckoutRepository: CheckoutRepository {
    private var orderId = UUID()
    private let amount: Amount
    private let latency: Duration

    public init(
        amount: Amount = Amount(minorUnits: 540_000, currency: "AED"),
        latency: Duration = .milliseconds(600)
    ) {
        self.amount = amount
        self.latency = latency
    }

    public func createOrder(idempotencyKey: IdempotencyKey) async throws -> Order {
        try? await Task.sleep(for: latency)
        orderId = UUID()
        return Order(
            id: orderId,
            state: .pending,
            originalAmount: amount,
            amount: amount,
            expiresAt: Date().addingTimeInterval(10 * 60),
            investments: []
        )
    }

    public func checkout(
        orderId: UUID,
        source: CheckoutFundingSource,
        applyRewards: Bool
    ) async throws -> CheckoutCreationResult {
        // `applyRewards` is intentionally unused in the v1 mock: rewards math
        // is backend-authoritative, so faking it here would invent semantics
        // that could diverge from the real response. The mock returns the
        // fixed fixture `amount` regardless.
        _ = applyRewards
        try? await Task.sleep(for: latency)
        switch source {
        case .wire:
            let instructions = WireInstructions(
                bankName: "Emirates NBD",
                swiftBic: "EBILAEAD",
                beneficiaryName: "Arvo Real Estate Ltd",
                iban: "AE070331234567890123456",
                reference: "ARVO-\(orderId.uuidString.prefix(8))",
                amount: amount
            )
            return .wireInstructions(instructions, orderId: orderId)
        case .newCardToken, .savedCard, .applePay, .wallet:
            return .completed(orderId: orderId)
        }
    }

    public func snapshot(orderId: UUID) async throws -> Order {
        Order(
            id: orderId,
            state: .completed,
            originalAmount: amount,
            amount: amount,
            expiresAt: nil,
            investments: []
        )
    }

    public func cancel(orderId: UUID) async throws {}
}
#endif
