//
//  DeleteSavedCardEndpoint.swift
//  Networking
//

import Foundation

/// `DELETE /api/v1/saved-cards/{id}` — soft-delete an active saved card so
/// it disappears from future lists. Returns 204.
public struct DeleteSavedCardEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path: String
    public let method: HTTPMethod = .delete
    public let authentication: AuthStrategy = .user

    public init(id: UUID) {
        self.path = "/api/v1/saved-cards/\(id.uuidString)"
    }
}
