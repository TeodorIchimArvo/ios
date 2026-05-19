import Foundation

public enum CheckoutCreationResult: Hashable, Sendable {
    case psp(orderId: UUID, redirectUrl: URL?)
    case wireInstructions(WireInstructions, orderId: UUID)
    /// Order moved straight to COMPLETED inline — wallet funding pays the
    /// full balance with no PSP / wire instructions to surface.
    case completed(orderId: UUID)
}

public protocol CheckoutRepository: Sendable {
    func createOrder(idempotencyKey: IdempotencyKey) async throws -> Order

    func checkout(
        orderId: UUID,
        source: CheckoutFundingSource,
        applyRewards: Bool
    ) async throws -> CheckoutCreationResult

    func snapshot(orderId: UUID) async throws -> Order

    func cancel(orderId: UUID) async throws
}
