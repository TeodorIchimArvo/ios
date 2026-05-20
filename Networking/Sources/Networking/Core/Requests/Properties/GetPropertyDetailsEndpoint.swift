//
//  GetPropertyDetailsEndpoint.swift
//  Networking
//
//  Created by Farid Shabonov on 16.05.2026.
//

import Foundation

/// `GET /properties/{propertyId}` — Arvo backend-core property detail by id.
public struct GetPropertyDetailsEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path: String
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user

    public init(propertyId: UUID) {
        self.path = "/properties/\(propertyId.uuidString)"
    }
}
