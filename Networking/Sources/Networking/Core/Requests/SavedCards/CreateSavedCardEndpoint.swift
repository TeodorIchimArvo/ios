//
//  CreateSavedCardEndpoint.swift
//  Networking
//

import Foundation

/// `POST /api/v1/saved-cards` — start Tap card verification with saving enabled.
/// If the response's `redirectUrl` is set, the user must complete 3DS, then
/// poll `GetSavedCardEndpoint` to recover the final state.
public struct CreateSavedCardEndpoint: RequestType {
    public typealias Parameters = SaveCardRequest

    public let api: API = .backendCore
    public let path = "/api/v1/saved-cards"
    public let method: HTTPMethod = .post
    public let authentication: AuthStrategy = .user
    public let parameters: SaveCardRequest?

    public init(body: SaveCardRequest) {
        self.parameters = body
    }
}
