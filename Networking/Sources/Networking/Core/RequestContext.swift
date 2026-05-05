//
//  RequestContext.swift
//  Networking
//
//  Snapshot of the metadata interceptors and performers need from a
//  `RequestType` without being generic over the conforming type.
//

import Foundation

public struct RequestContext: Sendable {
    public let api: API
    public let path: String
    public let method: HTTPMethod
    public let authentication: AuthStrategy

    public init(api: API, path: String, method: HTTPMethod, authentication: AuthStrategy) {
        self.api = api
        self.path = path
        self.method = method
        self.authentication = authentication
    }
}
