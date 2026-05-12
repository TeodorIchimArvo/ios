import Foundation
import Networking
import PaymentsDomain

public struct NetworkDepositRepository: DepositRepository {
    private let client: NetworkClient

    public init(client: NetworkClient) {
        self.client = client
    }

    public func create(
        idempotencyKey: IdempotencyKey,
        amount: DomainMoneyValue,
        source: PaymentSource
    ) async throws -> DepositCreationResult {
        let request = CreateDepositRequest(
            idempotencyKey: idempotencyKey.raw,
            amount: MoneyValue(minorAmount: amount.minorAmount, currency: amount.currency),
            source: DepositPaymentSourceMapper.toBackend(source)
        )
        let response = try await client.request(
            request: CreateDepositEndpoint(body: request),
            responseType: CreateDepositResponse.self
        )
        switch response {
        case .psp(let psp):
            return .psp(resourceId: psp.resourceId, redirectUrl: psp.redirectUrl.flatMap(URL.init(string:)))
        case .wire:
            return .wireInstructions
        }
    }

    public func snapshot(id: UUID?, chargeId: String?) async throws -> DepositSnapshot {
        let dto = try await client.request(
            request: GetTapDepositEndpoint(id: id, chargeId: chargeId),
            responseType: TapDepositDto.self
        )
        return DepositSnapshot(id: dto.id, state: mapState(dto.state))
    }

    private func mapState(_ state: TapDepositState) -> DepositSnapshotState {
        switch state {
        case .created: return .created
        case .initiated: return .initiated
        case .captured: return .captured
        case .completed: return .completed
        case .failed: return .failed
        }
    }
}

enum DepositPaymentSourceMapper {
    static func toBackend(_ source: PaymentSource) -> DepositPaymentSource {
        switch source {
        case .newCardToken(let token, let save):
            return .card(tokenId: token.raw, saveCard: save)
        case .savedCard(let id):
            return .savedCard(cardId: id)
        case .applePay(let data):
            return .applePay(tokenData: data.json)
        }
    }
}
