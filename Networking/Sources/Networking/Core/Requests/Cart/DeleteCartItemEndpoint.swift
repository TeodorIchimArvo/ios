//
//  DeleteCartItemEndpoint.swift
//  Networking
//

import Foundation

/// `DELETE /api/v1/cart-items/{cartItemId}` — remove a single cart item.
public struct DeleteCartItemEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path: String
    public let method: HTTPMethod = .delete
    public let authentication: AuthStrategy = .user

    public init(cartItemId: UUID) {
        self.path = "/api/v1/cart-items/\(cartItemId.uuidString)"
    }
}
