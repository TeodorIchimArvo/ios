//
//  SupabaseAuthInterceptor.swift
//  Networking
//
//  Applies the Supabase auth headers based on the request's `AuthStrategy`:
//
//  - `.none`            → no Authorization, no apikey.
//  - `.anon`            → `Authorization: Bearer <anonKey>`.
//  - `.user`            → `Authorization: Bearer <session token>` from `AuthTokenProvider`.
//
//  For any Supabase Edge call (`api == .supabaseEdge`), the `apikey` header
//  is also set — Supabase requires it on every Edge Function request.
//

import Foundation

public struct SupabaseAuthInterceptor: RequestInterceptor {
    private let config: BackendConfig
    private let tokenProvider: AuthTokenProvider

    public init(
        config: BackendConfig = SupabaseConfig.shared,
        tokenProvider: AuthTokenProvider = SupabaseAuthTokenProvider()
    ) {
        self.config = config
        self.tokenProvider = tokenProvider
    }

    public func intercept(_ urlRequest: URLRequest, context: RequestContext) async throws -> URLRequest {
        var request = urlRequest

        switch context.authentication {
        case .none:
            break
        case .anon:
            request.setValue("Bearer \(config.supabaseAnonKey)", forHTTPHeaderField: "Authorization")
        case .user:
            if let token = await tokenProvider.currentAccessToken() {
                request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            }
        }

        if context.api == .supabaseEdge {
            request.setValue("apikey \(config.supabaseAnonKey)", forHTTPHeaderField: "apikey")
        }

        return request
    }
}
