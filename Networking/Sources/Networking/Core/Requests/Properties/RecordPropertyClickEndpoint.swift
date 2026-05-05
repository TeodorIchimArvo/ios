//
//  RecordPropertyClickEndpoint.swift
//  Networking
//

import Foundation

/// `POST /properties/{propertyId}/clicks` — analytics endpoint. Returns 204.
/// Admin/ops users are silently ignored by the backend.
public struct RecordPropertyClickEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path: String
    public let method: HTTPMethod = .post
    public let authentication: AuthStrategy = .user

    public init(propertyId: UUID) {
        self.path = "/properties/\(propertyId.uuidString)/clicks"
    }
}
