//
//  ListCartItemsEndpoint.swift
//  Networking
//

import Foundation

/// `GET /api/v1/cart-items` — investor's cart with funding and eligibility
/// snapshots per item.
public struct ListCartItemsEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/api/v1/cart-items"
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user

    public init() {}
}
