import Foundation
import Networking
import PaymentsDomain

public struct NetworkSavedCardRepository: SavedCardRepository {
    private let client: NetworkClient

    public init(client: NetworkClient) {
        self.client = client
    }

    public func list() async throws -> [SavedCard] {
        let dtos = try await client.request(
            request: ListSavedCardsEndpoint(),
            responseType: [TapSavedCardDto].self
        )
        return dtos.map(SavedCardMapper.toDomain)
    }

    public func create(tokenId: CardToken) async throws -> SavedCardCreationReceipt {
        let psp = try await client.request(
            request: CreateSavedCardEndpoint(body: SaveCardRequest(tokenId: tokenId.raw)),
            responseType: PspInstructionsDto.self
        )
        let card = try? await client.request(
            request: GetSavedCardEndpoint(id: psp.resourceId),
            responseType: TapSavedCardDto.self
        )
        return SavedCardCreationReceipt(
            resourceId: psp.resourceId,
            redirectUrl: psp.redirectUrl.flatMap(URL.init(string:)),
            verifyId: card?.verifyId
        )
    }

    public func get(id: UUID?, verifyId: String?, cardId: String?) async throws -> SavedCard {
        let dto = try await client.request(
            request: GetSavedCardEndpoint(id: id, verifyId: verifyId, cardId: cardId),
            responseType: TapSavedCardDto.self
        )
        return SavedCardMapper.toDomain(dto)
    }

    public func delete(id: UUID) async throws {
        try await client.request(request: DeleteSavedCardEndpoint(id: id))
    }
}

enum SavedCardMapper {
    static func toDomain(_ dto: TapSavedCardDto) -> SavedCard {
        SavedCard(
            id: dto.id,
            state: mapState(dto.state),
            brand: dto.brand.map(CardBrand.init(rawCode:)),
            lastFour: dto.lastFour,
            expMonth: dto.expMonth,
            expYear: dto.expYear,
            createdAt: dto.createdAt
        )
    }

    private static func mapState(_ state: TapSavedCardState) -> SavedCardState {
        switch state {
        case .pending: return .pending
        case .active: return .active
        case .failed: return .failed
        case .deleted: return .deleted
        }
    }
}
