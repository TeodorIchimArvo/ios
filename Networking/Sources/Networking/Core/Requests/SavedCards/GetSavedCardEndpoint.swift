//
//  GetSavedCardEndpoint.swift
//  Networking
//

import Foundation

/// `GET /api/v1/saved-cards/by` — resolve a saved card by exactly one of
/// Arvo `id`, Tap `chargeId`, or Tap `cardId`. Used to recover state after a
/// 3DS redirect.
public struct GetSavedCardEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/api/v1/saved-cards/by"
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user
    public let query: [URLQueryItem]

    public init(id: UUID? = nil, chargeId: String? = nil, cardId: String? = nil) {
        var items: [URLQueryItem] = []
        if let id = id { items.append(URLQueryItem(name: "id", value: id.uuidString)) }
        if let chargeId = chargeId { items.append(URLQueryItem(name: "chargeId", value: chargeId)) }
        if let cardId = cardId { items.append(URLQueryItem(name: "cardId", value: cardId)) }
        self.query = items
    }
}
