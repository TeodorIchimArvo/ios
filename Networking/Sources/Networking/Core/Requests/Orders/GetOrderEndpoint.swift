//
//  GetOrderEndpoint.swift
//  Networking
//

import Foundation

/// `GET /api/v1/orders/{orderId}` — order detail with investments and
/// optional payment.
public struct GetOrderEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path: String
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user

    public init(orderId: UUID) {
        self.path = "/api/v1/orders/\(orderId.uuidString)"
    }
}
