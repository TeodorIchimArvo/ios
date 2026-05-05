//
//  CreateDepositEndpoint.swift
//  Networking
//

import Foundation

/// `POST /api/v1/deposits` — start a wallet top-up. Response is either
/// PSP instructions (for CARD/SAVED_CARD/APPLE_PAY/GOOGLE_PAY) or wire
/// instructions, depending on the chosen `source`.
public struct CreateDepositEndpoint: RequestType {
    public typealias Parameters = CreateDepositRequest

    public let api: API = .backendCore
    public let path = "/api/v1/deposits"
    public let method: HTTPMethod = .post
    public let authentication: AuthStrategy = .user
    public let parameters: CreateDepositRequest?

    public init(body: CreateDepositRequest) {
        self.parameters = body
    }
}
