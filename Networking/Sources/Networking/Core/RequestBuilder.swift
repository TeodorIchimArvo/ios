//
//  RequestBuilder.swift
//  Networking
//
//  Turns a `RequestType` into a base `URLRequest` with URL, method, query,
//  body, default headers, and the request's `customHeaders`. Does NOT
//  inject auth — that is the auth interceptor's job (Single Responsibility).
//

import Foundation

public protocol RequestBuilder {
    func makeURLRequest<Req: RequestType>(from request: Req) async throws -> URLRequest
}

public final class DefaultRequestBuilder: RequestBuilder {
    private let config: BackendConfig

    public init(config: BackendConfig = SupabaseConfig.shared) {
        self.config = config
    }

    public func makeURLRequest<Req: RequestType>(from request: Req) async throws -> URLRequest {
        let baseURL = try resolveBaseURL(for: request.api)

        guard var components = URLComponents(string: baseURL + request.path) else {
            throw NetworkingError.invalidURL
        }
        if !request.query.isEmpty {
            components.queryItems = request.query
        }
        guard let url = components.url else {
            throw NetworkingError.invalidURL
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = request.method.rawValue
        urlRequest.timeoutInterval = request.timeout
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")

        // Encode body for non-GET methods. `nil` ⇒ no body at all; `Data()` ⇒
        // empty body (rare). The default `RequestType.body(parameters:)`
        // returns nil when `parameters` is nil.
        if request.method != .get {
            do {
                if let bodyData = try request.body(parameters: request.parameters) {
                    urlRequest.httpBody = bodyData
                }
            } catch {
                throw NetworkingError.encoding(error)
            }
        }

        // Apply request-supplied headers last so they override defaults.
        for (key, value) in request.customHeaders {
            urlRequest.setValue(value, forHTTPHeaderField: key)
        }

        return urlRequest
    }

    private func resolveBaseURL(for api: API) throws -> String {
        switch api {
        case .supabaseEdge:
            guard !config.supabaseURL.isEmpty else { throw NetworkingError.invalidURL }
            return "\(config.supabaseURL)/functions/v1"
        case .backendCore:
            guard !config.backendCoreURL.isEmpty else { throw NetworkingError.invalidURL }
            return config.backendCoreURL
        }
    }
}
