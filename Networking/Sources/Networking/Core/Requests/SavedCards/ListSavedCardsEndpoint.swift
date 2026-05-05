//
//  ListSavedCardsEndpoint.swift
//  Networking
//

import Foundation

/// `GET /api/v1/saved-cards` — list active saved cards (excludes deleted /
/// failed / pending verification rows).
public struct ListSavedCardsEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/api/v1/saved-cards"
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user

    public init() {}
}
