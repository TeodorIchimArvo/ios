//
//  NetworkClient.swift
//  Networking
//
//  The protocol that runs `RequestType` values against the network, plus the
//  raw response envelope and the error type the client throws.
//

import Foundation

/// Raw response surface for callers that need to inspect status or headers
/// (rate limiting, pagination metadata, idempotency replays, etc.).
public struct NetworkingResponse {
    public let responseData: Data
    public let statusCode: Int
    public let responseHeader: [AnyHashable: Any]

    public init(responseData: Data, statusCode: Int, responseHeader: [AnyHashable: Any]) {
        self.responseData = responseData
        self.statusCode = statusCode
        self.responseHeader = responseHeader
    }
}

/// Errors a network call can produce. Callers can switch on this for
/// behaviour like "show login on 401" or "retry on transport". The 401/403/404
/// cases carry the response body so callers can read structured error payloads
/// (e.g. backend-core's `ErrorResponse { code, message, attributes }`).
public enum NetworkingError: Error {
    case invalidURL
    case unauthorized(body: Data)                                // 401
    case forbidden(body: Data)                                   // 403
    case notFound(body: Data)                                    // 404
    case http(statusCode: Int, body: Data, response: HTTPURLResponse)
    case encoding(Error)
    case decoding(Error)
    case transport(URLError)
    case unknown(Error)
}

extension NetworkingError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .unauthorized(let body):
            return "401 Unauthorized\(Self.bodyPreview(body))"
        case .forbidden(let body):
            return "403 Forbidden\(Self.bodyPreview(body))"
        case .notFound(let body):
            return "404 Not Found\(Self.bodyPreview(body))"
        case .http(let statusCode, let body, _):
            return "HTTP \(statusCode)\(Self.bodyPreview(body))"
        case .encoding(let error):
            return "Failed to encode request body: \(error.localizedDescription)"
        case .decoding(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .transport(let error):
            return "Network transport error: \(error.localizedDescription)"
        case .unknown(let error):
            return "Unexpected networking error: \(error.localizedDescription)"
        }
    }

    /// Best-effort preview of an error response body for log lines.
    /// Trims whitespace and truncates so a 5 KB JSON payload doesn't drown the message.
    private static func bodyPreview(_ data: Data) -> String {
        guard !data.isEmpty,
              let raw = String(data: data, encoding: .utf8) else { return "" }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }
        let preview = trimmed.count > 200 ? String(trimmed.prefix(200)) + "…" : trimmed
        return " — \(preview)"
    }
}

public protocol NetworkClient {
    /// Decode the response body into an explicit type. Use this when the
    /// caller knows the response shape; the type is also recoverable from
    /// the call site (`responseType: Foo.self`).
    func request<Req: RequestType, T: Decodable>(request: Req, responseType: T.Type) async throws -> T

    /// Fire-and-forget: validate the HTTP status and discard the body.
    /// Useful for 204 endpoints and side-effect-only POSTs (e.g. clicks).
    func request<Req: RequestType>(request: Req) async throws

    /// Return the raw response bytes without decoding. The 2xx status check
    /// still runs.
    func requestData<Req: RequestType>(request: Req) async throws -> Data

    /// Return the full response envelope (data + status + headers) without
    /// decoding the body.
    func requestRaw<Req: RequestType>(request: Req) async throws -> NetworkingResponse
}
