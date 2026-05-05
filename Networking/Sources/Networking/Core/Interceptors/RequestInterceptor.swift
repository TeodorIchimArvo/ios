//
//  RequestInterceptor.swift
//  Networking
//
//  Transforms a built `URLRequest` before it goes out. Composed in order by
//  the `NetworkClient`. Implementations may add headers, sign bodies, swap
//  base URLs for tests, etc.
//

import Foundation

public protocol RequestInterceptor {
    func intercept(_ urlRequest: URLRequest, context: RequestContext) async throws -> URLRequest
}
