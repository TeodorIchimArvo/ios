//
//  GetCurrentTermsEndpoint.swift
//  Networking
//

import Foundation

/// `GET /terms/current` — public endpoint, no auth required.
/// Returns the current published Terms & Conditions version.
public struct GetCurrentTermsEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/terms/current"
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .none

    public init() {}
}
