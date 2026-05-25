import CommonDomain
import Foundation
import Networking
import PaymentsDomain

public struct NetworkCheckoutRepository: CheckoutRepository {
    private let client: NetworkClient

    public init(client: NetworkClient) {
        self.client = client
    }

    public func createOrder(idempotencyKey: IdempotencyKey) async throws -> Order {
        let dto = try await client.request(
            request: CreateOrderEndpoint(body: CreateOrderRequest(idempotencyKey: idempotencyKey.raw)),
            responseType: OrderDetailedDto.self
        )
        return OrderMapper.toDomain(dto)
    }

    public func checkout(
        orderId: UUID,
        source: CheckoutFundingSource,
        applyRewards: Bool
    ) async throws -> CheckoutCreationResult {
        let body = CreateCheckoutRequest(
            applyRewards: applyRewards,
            source: CheckoutFundingSourceMapper.toRequestBody(source)
        )
        let response = try await client.request(
            request: CreateCheckoutEndpoint(orderId: orderId, body: body),
            responseType: CreateCheckoutResponse.self
        )
        let resolvedOrderId = response.order.id
        if let psp = response.pspInstructions {
            return .psp(orderId: resolvedOrderId, redirectUrl: psp.redirectUrl.flatMap(URL.init(string:)))
        }
        if let wire = response.wireInstructions {
            return .wireInstructions(CheckoutWireInstructionsMapper.toDomain(wire), orderId: resolvedOrderId)
        }
        return .completed(orderId: resolvedOrderId)
    }

    public func snapshot(orderId: UUID) async throws -> Order {
        let dto = try await client.request(
            request: GetOrderEndpoint(orderId: orderId),
            responseType: OrderDetailedDto.self
        )
        return OrderMapper.toDomain(dto)
    }

    public func cancel(orderId: UUID) async throws {
        try await client.request(request: CancelOrderEndpoint(orderId: orderId))
    }
}

/// Checkout's `WireInstructionsDto` is response-only (`Decodable`), so it
/// can't reuse `WireInstructionsMapper` directly — but the shape matches.
enum CheckoutWireInstructionsMapper {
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
