//
//  CancelOrderEndpoint.swift
//  Networking
//

import Foundation

/// `DELETE /api/v1/orders/{orderId}` — cancel a pending order, releasing
/// locked shares. Idempotent (204 on already-cancelled). Returns 409 for
/// non-pending terminal orders.
public struct CancelOrderEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path: String
    public let method: HTTPMethod = .delete
    public let authentication: AuthStrategy = .user

    public init(orderId: UUID) {
        self.path = "/api/v1/orders/\(orderId.uuidString)"
    }
}
