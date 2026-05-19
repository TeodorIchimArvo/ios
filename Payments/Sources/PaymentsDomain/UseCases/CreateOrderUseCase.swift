import Foundation

public protocol CreateOrderUseCase: Sendable {
    func execute() async throws -> Order
}

public struct DefaultCreateOrderUseCase: CreateOrderUseCase {
    private let repository: CheckoutRepository
    private let idempotency: IdempotencyKeyGenerator

    public init(repository: CheckoutRepository, idempotency: IdempotencyKeyGenerator) {
        self.repository = repository
        self.idempotency = idempotency
    }

    public func execute() async throws -> Order {
        try await repository.createOrder(idempotencyKey: idempotency.newKey())
    }
}
