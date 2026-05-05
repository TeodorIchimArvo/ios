//
//  ListOrdersEndpoint.swift
//  Networking
//

import Foundation

/// `GET /api/v1/orders` — investor's order history with investments and
/// optional payment snapshots.
public struct ListOrdersEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/api/v1/orders"
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user

    public init() {}
}
