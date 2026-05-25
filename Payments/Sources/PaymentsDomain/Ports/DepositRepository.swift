import CommonDomain
import Foundation

public enum DepositCreationResult: Hashable, Sendable {
    case psp(resourceId: UUID, redirectUrl: URL?)
    case wireInstructions(WireInstructions)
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
        amount: Amount,
        source: PaymentSource
    ) async throws -> DepositCreationResult

    func snapshot(id: UUID?, chargeId: String?) async throws -> DepositSnapshot
}
