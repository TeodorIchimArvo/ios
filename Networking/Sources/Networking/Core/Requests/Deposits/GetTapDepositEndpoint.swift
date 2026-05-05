//
//  GetTapDepositEndpoint.swift
//  Networking
//

import Foundation

/// `GET /api/v1/deposits/tap` — recover the state of a Tap-backed deposit
/// after checkout / 3DS redirect. Pass exactly one of `id` (preferred) or
/// `chargeId` (fallback when local state was lost during redirect).
public struct GetTapDepositEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/api/v1/deposits/tap"
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user
    public let query: [URLQueryItem]

    public init(id: UUID? = nil, chargeId: String? = nil) {
        var items: [URLQueryItem] = []
        if let id = id { items.append(URLQueryItem(name: "id", value: id.uuidString)) }
        if let chargeId = chargeId { items.append(URLQueryItem(name: "chargeId", value: chargeId)) }
        self.query = items
    }
}
