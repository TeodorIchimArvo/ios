//
//  CreateKycEddSessionEndpoint.swift
//  Networking
//

import Foundation

/// `POST /api/v2/kyc/edd/session` — create a dedicated Ondato EDD session.
/// Only valid while the newest EDD case is in `PENDING_USER`.
/// Throttled (429) for 10s after the latest creation attempt.
public struct CreateKycEddSessionEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/api/v2/kyc/edd/session"
    public let method: HTTPMethod = .post
    public let authentication: AuthStrategy = .user

    public init() {}
}
