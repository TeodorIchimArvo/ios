//
//  GetUserMeEndpoint.swift
//  Networking
//

import Foundation

/// `GET /user/me` — canonical user profile, single source of truth for the
/// T&C acceptance gate used before starting KYC pre-screening. Introduced
/// alongside the Sumsub migration SDR.
public struct GetUserMeEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/user/me"
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user

    public init() {}
}
