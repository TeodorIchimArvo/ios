//
//  CreateCheckoutEndpoint.swift
//  Networking
//

import Foundation

/// `POST /api/v1/orders/{orderId}/checkout` — choose the funding route and
/// advance the order through checkout. Returns the order plus PSP or wire
/// instructions when applicable.
public struct CreateCheckoutEndpoint: RequestType {
    public typealias Parameters = CreateCheckoutRequest

    public let api: API = .backendCore
    public let path: String
    public let method: HTTPMethod = .post
    public let authentication: AuthStrategy = .user
    public let parameters: CreateCheckoutRequest?

    public init(orderId: UUID, body: CreateCheckoutRequest) {
        self.path = "/api/v1/orders/\(orderId.uuidString)/checkout"
        self.parameters = body
    }
}
