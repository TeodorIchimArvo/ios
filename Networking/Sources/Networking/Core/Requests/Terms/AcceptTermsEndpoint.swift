//
//  AcceptTermsEndpoint.swift
//  Networking
//

import Foundation

/// `POST /terms/accept` — record that the authenticated user accepted the
/// current Terms. Required before pre-screening (otherwise pre-screening
/// returns 409).
public struct AcceptTermsEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/terms/accept"
    public let method: HTTPMethod = .post
    public let authentication: AuthStrategy = .user

    public init() {}
}
