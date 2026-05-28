//
//  GetSavedBankValidationConfigEndpoint.swift
//  Networking
//

import Foundation

/// `GET /api/v1/saved-banks/validation-config` — fetch the raw validation
/// config the backend uses to validate `CreateSavedBankRequest`. The client
/// uses this to keep its own checks aligned with the server's rules.
public struct GetSavedBankValidationConfigEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/api/v1/saved-banks/validation-config"
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user

    public init() {}
}
