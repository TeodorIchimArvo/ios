import CommonDomain
import Foundation

public protocol MakeCheckoutUseCase: Sendable {
    func execute(
        orderId: UUID,
        amount: Amount,
        selection: CheckoutMethodSelection,
        applyRewards: Bool
    ) async throws -> CheckoutOutcome
}
