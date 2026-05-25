import CommonDTO
import CommonDomain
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
        amount: Amount,
        source: PaymentSource
    ) async throws -> DepositCreationResult {
        let request = CreateDepositRequest(
            idempotencyKey: idempotencyKey.raw,
            amount: MoneyValue(minorAmount: amount.minorUnits, currency: amount.currency),
            source: DepositPaymentSourceMapper.toRequestBody(source)
        )
        let response = try await client.request(
            request: CreateDepositEndpoint(body: request),
            responseType: CreateDepositResponse.self
        )
        switch response {
        case .psp(let psp):
            return .psp(resourceId: psp.resourceId, redirectUrl: psp.redirectUrl.flatMap(URL.init(string:)))
        case .wire(let dto):
            return .wireInstructions(WireInstructionsMapper.toDomain(dto))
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
    static func toRequestBody(_ source: PaymentSource) -> DepositPaymentSource {
        switch source {
        case .newCardToken(let token, let save):
            return .card(tokenId: token.raw, saveCard: save)
        case .savedCard(let id):
            return .savedCard(cardId: id)
        case .applePay(let data):
            return .applePay(tokenData: data.json)
        case .wire:
            return .wire
        }
    }
}

/// Drops the encrypted virtual-account number from the backend payload —
/// the UI surfaces only the human-readable IBAN.
enum WireInstructionsMapper {
    static func toDomain(_ dto: WireInstructionsDto) -> WireInstructions {
        WireInstructions(
            bankName: dto.bankName,
            swiftBic: dto.swiftBic,
            beneficiaryName: dto.beneficiaryName,
            iban: dto.iban,
            reference: dto.reference,
            amount: Amount(minorUnits: dto.amount.minorAmount, currency: dto.amount.currency)
        )
    }
}
