//
//  ListSavedBanksEndpoint.swift
//  Networking
//

import Foundation

/// `GET /api/v1/saved-banks` — list the authenticated user's saved banks
/// excluding soft-deleted rows.
public struct ListSavedBanksEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/api/v1/saved-banks"
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user

    public init() {}
}
