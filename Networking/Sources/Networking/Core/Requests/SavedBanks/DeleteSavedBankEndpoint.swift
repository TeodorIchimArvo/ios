//
//  DeleteSavedBankEndpoint.swift
//  Networking
//

import Foundation

/// `DELETE /api/v1/saved-banks/{savedBankId}` — soft-delete a saved bank.
/// Idempotent; repeated calls keep returning 204.
public struct DeleteSavedBankEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path: String
    public let method: HTTPMethod = .delete
    public let authentication: AuthStrategy = .user

    public init(savedBankId: UUID) {
        self.path = "/api/v1/saved-banks/\(savedBankId.uuidString)"
    }
}
