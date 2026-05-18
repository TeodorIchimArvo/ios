//
//  GetUserMeEndpoint.swift
//  Networking
//

import Foundation

public struct GetUserMeEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/api/v1/user/me"
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user

    public init() {}
}
