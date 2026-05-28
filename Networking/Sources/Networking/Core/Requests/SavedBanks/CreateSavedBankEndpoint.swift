//
//  CreateSavedBankEndpoint.swift
//  Networking
//

import Foundation

/// `POST /api/v1/saved-banks` — register a new bank account for the
/// authenticated investor. Idempotent on `accountIdentifier`: repeating the
/// same payload returns the existing bank without creating a duplicate.
public struct CreateSavedBankEndpoint: RequestType {
    public typealias Parameters = CreateSavedBankRequest

    public let api: API = .backendCore
    public let path = "/api/v1/saved-banks"
    public let method: HTTPMethod = .post
    public let authentication: AuthStrategy = .user
    public let parameters: CreateSavedBankRequest?

    public init(body: CreateSavedBankRequest) {
        self.parameters = body
    }
}
