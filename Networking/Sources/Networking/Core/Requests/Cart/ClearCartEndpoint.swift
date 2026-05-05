//
//  ClearCartEndpoint.swift
//  Networking
//

import Foundation

/// `DELETE /api/v1/cart-items` — remove every cart item. Idempotent;
/// deleting an already empty cart still returns 204.
public struct ClearCartEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/api/v1/cart-items"
    public let method: HTTPMethod = .delete
    public let authentication: AuthStrategy = .user

    public init() {}
}
