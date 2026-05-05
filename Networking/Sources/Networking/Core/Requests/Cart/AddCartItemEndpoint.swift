//
//  AddCartItemEndpoint.swift
//  Networking
//

import Foundation

/// `POST /api/v1/cart-items` — upsert a property + amount in the cart.
/// Backend enforces funding state and AED whole-amount rules.
public struct AddCartItemEndpoint: RequestType {
    public typealias Parameters = AddCartItemRequest

    public let api: API = .backendCore
    public let path = "/api/v1/cart-items"
    public let method: HTTPMethod = .post
    public let authentication: AuthStrategy = .user
    public let parameters: AddCartItemRequest?

    public init(body: AddCartItemRequest) {
        self.parameters = body
    }
}
