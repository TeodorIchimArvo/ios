import Foundation

public protocol CancelOrderUseCase: Sendable {
    func execute(orderId: UUID) async throws
}

public struct DefaultCancelOrderUseCase: CancelOrderUseCase {
    private let repository: CheckoutRepository

    public init(repository: CheckoutRepository) {
        self.repository = repository
    }

    public func execute(orderId: UUID) async throws {
        try await repository.cancel(orderId: orderId)
    }
}
