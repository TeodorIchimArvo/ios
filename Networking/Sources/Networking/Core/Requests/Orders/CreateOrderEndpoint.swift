//
//  CreateOrderEndpoint.swift
//  Networking
//

import Foundation

/// `POST /api/v1/orders` — snapshot the current cart into a pending order.
/// Idempotent on `idempotencyKey`.
public struct CreateOrderEndpoint: RequestType {
    public typealias Parameters = CreateOrderRequest

    public let api: API = .backendCore
    public let path = "/api/v1/orders"
    public let method: HTTPMethod = .post
    public let authentication: AuthStrategy = .user
    public let parameters: CreateOrderRequest?

    public init(body: CreateOrderRequest) {
        self.parameters = body
    }
}
