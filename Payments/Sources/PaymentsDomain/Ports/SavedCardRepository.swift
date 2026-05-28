import Foundation

/// Result of a `create` call. Mirrors the backend's PSP response shape so the
/// domain doesn't have to import Networking.
public struct SavedCardCreationReceipt: Hashable, Sendable {
    public let resourceId: UUID
    public let redirectUrl: URL?
    public let chargeId: String?

    public init(resourceId: UUID, redirectUrl: URL?, chargeId: String?) {
        self.resourceId = resourceId
        self.redirectUrl = redirectUrl
        self.chargeId = chargeId
    }
}

public protocol SavedCardRepository: Sendable {
    func list() async throws -> [SavedCard]
    func create(tokenId: CardToken) async throws -> SavedCardCreationReceipt
    func get(id: UUID?, chargeId: String?, cardId: String?) async throws -> SavedCard
    func delete(id: UUID) async throws
}
