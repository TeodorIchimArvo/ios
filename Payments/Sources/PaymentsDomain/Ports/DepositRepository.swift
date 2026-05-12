import Foundation

/// Domain-level money value used by deposit-related ports. Mirrors the
/// backend's `MoneyValue` (minor units + ISO currency) without leaking the
/// Networking type into the domain.
public struct DomainMoneyValue: Hashable, Sendable {
    public let minorAmount: Int64
    public let currency: String

    public init(minorAmount: Int64, currency: String) {
        self.minorAmount = minorAmount
        self.currency = currency
    }
}

public enum DepositCreationResult: Hashable, Sendable {
    case psp(resourceId: UUID, redirectUrl: URL?)
    case wireInstructions
}

public enum DepositSnapshotState: Hashable, Sendable {
    case created
    case initiated
    case captured
    case completed
    case failed
}

public struct DepositSnapshot: Hashable, Sendable {
    public let id: UUID
    public let state: DepositSnapshotState

    public init(id: UUID, state: DepositSnapshotState) {
        self.id = id
        self.state = state
    }
}

public protocol DepositRepository: Sendable {
    func create(
        idempotencyKey: IdempotencyKey,
        amount: DomainMoneyValue,
        source: PaymentSource
    ) async throws -> DepositCreationResult

    func snapshot(id: UUID?, chargeId: String?) async throws -> DepositSnapshot
}
