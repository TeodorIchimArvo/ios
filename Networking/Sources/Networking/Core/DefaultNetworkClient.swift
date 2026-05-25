//
//  DefaultNetworkClient.swift
//  Networking
//
//  Composition root for the networking stack:
//
//      RequestBuilder       — builds a base URLRequest from a RequestType
//      [RequestInterceptor] — transforms the URLRequest (auth, signing, …)
//      URLSession           — sends it
//      ResponsePerformer?   — runs side effects / transforms on the outcome
//
//  All external dependencies (config, session token, logout sink, URLSession)
//  are injected through `make()` so the client can be reconstituted in tests
//  without touching `SupabaseConfig.shared` or `SupabaseClientManager.shared`.
//

import Foundation

public final class DefaultNetworkClient: NetworkClient {
    public static let shared = DefaultNetworkClient.make()

    private let requestBuilder: RequestBuilder
    private let requestInterceptors: [RequestInterceptor]
    private let responsePerformer: ResponsePerformer?
    private let session: URLSession

    public init(
        requestBuilder: RequestBuilder,
        requestInterceptors: [RequestInterceptor],
        responsePerformer: ResponsePerformer?,
        session: URLSession = .shared
    ) {
        self.requestBuilder = requestBuilder
        self.requestInterceptors = requestInterceptors
        self.responsePerformer = responsePerformer
        self.session = session
    }

    /// Convenience factory that wires production defaults: Supabase config,
    /// Supabase session token provider, the logout-on-401 performer over a
    /// notification-posting sink, and `URLSession.shared`.
    public static func make(
        config: BackendConfig = SupabaseConfig.shared,
        tokenProvider: AuthTokenProvider = SupabaseAuthTokenProvider(),
        logoutSink: LogoutSink = NotificationLogoutSink(),
        extraInterceptors: [RequestInterceptor] = [],
        rootResponsePerformer: ResponsePerformer? = nil,
        session: URLSession = .shared
    ) -> DefaultNetworkClient {
        let interceptors: [RequestInterceptor] = [
            SupabaseAuthInterceptor(config: config, tokenProvider: tokenProvider)
        ] + extraInterceptors

        // If the caller provided a root performer, wire logout as the outermost
        // node so it always sees the original outcome before anything else
        // mutates it. Otherwise the standalone logout performer is the root.
        let performer: ResponsePerformer = LogoutOnUnauthorizedPerformer(
            sink: logoutSink,
            next: rootResponsePerformer
        )

        return DefaultNetworkClient(
            requestBuilder: DefaultRequestBuilder(config: config),
            requestInterceptors: interceptors,
            responsePerformer: performer,
            session: session
        )
    }

    // MARK: - NetworkClient

    public func request<Req: RequestType, T: Decodable>(request: Req, responseType: T.Type) async throws -> T {
        let (data, _) = try await execute(request: request)

        if data.isEmpty {
            if let empty = EmptyResponse() as? T {
                return empty
            }
            print("❌ NetworkClient - Empty response body but expected \(T.self)")
            throw NetworkingError.decoding(
                DecodingError.dataCorrupted(
                    .init(codingPath: [], debugDescription: "Empty response body for \(T.self)")
                )
            )
        }

        do {
            return try request.decoder.decode(T.self, from: data)
        } catch {
            print("❌ NetworkClient - Decode failed for \(T.self): \(error)")
            throw NetworkingError.decoding(error)
        }
    }

    public func request<Req: RequestType>(request: Req) async throws {
        _ = try await execute(request: request)
    }

    public func requestData<Req: RequestType>(request: Req) async throws -> Data {
        let (data, _) = try await execute(request: request)
        return data
    }

    public func requestRaw<Req: RequestType>(request: Req) async throws -> NetworkingResponse {
        let (data, response) = try await execute(request: request)
        return NetworkingResponse(
            responseData: data,
            statusCode: response.statusCode,
            responseHeader: response.allHeaderFields
        )
    }

    // MARK: - Execute

    private func execute<Req: RequestType>(request: Req) async throws -> (Data, HTTPURLResponse) {
        // 1. Build base URLRequest (URL, method, body, default + custom headers — no auth).
        var urlRequest = try await requestBuilder.makeURLRequest(from: request)

        let context = RequestContext(
            api: request.api,
            path: request.path,
            method: request.method,
            authentication: request.authentication
        )

        // 2. Apply request interceptors in order. Auth is one of these.
        for interceptor in requestInterceptors {
            urlRequest = try await interceptor.intercept(urlRequest, context: context)
        }

        if let body = urlRequest.httpBody, !body.isEmpty {
            #if DEBUG
            print("   ↪︎ Body:")
            print(Self.formatBodyForLog(body))
            #else
            print("   ↪︎ Body: <\(body.count) bytes — body logging disabled in release>")
            #endif
        }

        // 3. Send.
        let initialOutcome = await runNetwork(urlRequest, context: context)

        // 4. Pass through the response performer (logout, tracking, caching, …).
        let finalOutcome: ResponseOutcome
        if let performer = responsePerformer {
            finalOutcome = try await performer.perform(initialOutcome, context: context)
        } else {
            finalOutcome = initialOutcome
        }

        // 5. Surface the outcome.
        switch finalOutcome {
        case .success(let data, let response):
            return (data, response)
        case .failure(let error):
            throw error
        }
    }

    /// Issues the URLSession call and classifies the result into a `ResponseOutcome`.
    /// Does not throw — every failure becomes `.failure(NetworkingError)` so the
    /// performer chain can observe it.
    private func runNetwork(_ urlRequest: URLRequest, context: RequestContext) async -> ResponseOutcome {
        let urlString = urlRequest.url?.absoluteString ?? context.path
        let methodLabel = "\(context.method.rawValue) \(urlString)"

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: urlRequest)
        } catch let urlError as URLError {
            print("❌ NetworkClient \(methodLabel) — transport error: \(urlError.localizedDescription)")
            return .failure(.transport(urlError))
        } catch {
            print("❌ NetworkClient \(methodLabel) — unknown error: \(error.localizedDescription)")
            return .failure(.unknown(error))
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            print("❌ NetworkClient \(methodLabel) — non-HTTP response")
            return .failure(.unknown(URLError(.badServerResponse)))
        }

        let isSuccess = (200...299).contains(httpResponse.statusCode)
        // Success lines (including the URL) are DEBUG-only — they otherwise
        // leak request paths + query strings to syslog. Non-2xx responses
        // still log unconditionally so production failures stay diagnosable.
        #if DEBUG
        let prefix = isSuccess ? "📞" : "❌"
        print("\(prefix) NetworkClient \(methodLabel) → \(httpResponse.statusCode)")
        if !data.isEmpty {
            print("   ↳ Response:")
            print(Self.formatBodyForLog(data))
        }
        #else
        if !isSuccess {
            print("❌ NetworkClient \(methodLabel) → \(httpResponse.statusCode) — body suppressed in release")
        }
        #endif

        guard isSuccess else {
            switch httpResponse.statusCode {
            case 401: return .failure(.unauthorized(body: data))
            case 403: return .failure(.forbidden(body: data))
            case 404: return .failure(.notFound(body: data))
            default:  return .failure(.http(statusCode: httpResponse.statusCode, body: data, response: httpResponse))
            }
        }

        return .success(data: data, response: httpResponse)
    }

    // MARK: - JSON

    /// Pretty-prints a body for logging when it's valid JSON; falls back to
    /// raw UTF-8 otherwise. Emits the full payload (no truncation) — the
    /// console can handle it, and silently cutting bodies has bitten
    /// debugging sessions where the missing tail held the actual problem.
    private static func formatBodyForLog(_ data: Data) -> String {
        if let object = try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed]),
           let pretty = try? JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted]),
           let string = String(data: pretty, encoding: .utf8) {
            return string
        }
        if let raw = String(data: data, encoding: .utf8) {
            return raw
        }
        return "<non-utf8 \(data.count) bytes>"
    }
}
