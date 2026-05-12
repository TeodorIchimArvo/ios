//
//  RequestType.swift
//  Networking
//
//  Describes one HTTP endpoint. Each conforming type is a small value
//  describing path, method, query, body, auth, etc. The `NetworkClient`
//  consumes this description to issue the request.
//

import Foundation

/// A request body placeholder for endpoints that send no JSON payload.
public struct EmptyParameters: Encodable, Hashable, Sendable {
    public init() {}
}

public protocol RequestType {
    /// Strongly-typed request body. Defaults to `EmptyParameters` so endpoints
    /// without a body can omit the typealias.
    associatedtype Parameters: Encodable = EmptyParameters

    /// Which Arvo backend this endpoint targets — selects the base URL and
    /// the apikey-header rule.
    var api: API { get }

    /// Path component appended to the API's base URL (must start with `/`).
    var path: String { get }

    var method: HTTPMethod { get }

    /// How the client should authenticate. See `AuthStrategy`.
    var authentication: AuthStrategy { get }

    /// Headers merged on top of the client-injected defaults. Same-key
    /// entries here win, so callers can override `Authorization` for tests.
    var customHeaders: [String: String] { get }

    /// Per-request URLSession timeout. Default 30s.
    var timeout: TimeInterval { get }

    /// Query items appended to the URL. `[URLQueryItem]` (not a dict) so
    /// order is preserved and repeated keys (`?id=a&id=b`) are supported.
    var query: [URLQueryItem] { get }

    /// The typed body. `nil` means "no body" for non-GET methods.
    var parameters: Parameters? { get }

    /// Encode `parameters` to the request body bytes. Returns `nil` to mean
    /// "no body at all" (the client won't set `httpBody`). Returning `Data()`
    /// is also valid and means "send an empty body". Override only when the
    /// default JSON encoding doesn't fit (e.g. multipart, form-urlencoded).
    func body(parameters: Parameters?) throws -> Data?

    /// Decoder used to parse the response body. Override per-endpoint to
    /// customize date strategies, key conversion, etc.
    var decoder: JSONDecoder { get }
}

public extension RequestType {
    var customHeaders: [String: String] { [:] }
    var timeout: TimeInterval { 30 }
    var query: [URLQueryItem] { [] }
    var parameters: Parameters? { nil }

    /// Default JSON encoding with ISO-8601 dates. Returns `nil` when
    /// `parameters` is nil — the client treats that as "no body".
    func body(parameters: Parameters?) throws -> Data? {
        guard let parameters else { return nil }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(parameters)
    }

    var decoder: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601WithFractionalSeconds
        return decoder
    }
}
