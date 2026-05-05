//
//  AuthTokenProvider.swift
//  Networking
//
//  Abstract over Supabase Auth so the auth interceptor depends only on
//  "give me the current user's bearer token". The Supabase-backed
//  implementation auto-refreshes via the SDK; tests inject a fake.
//

import Foundation

public protocol AuthTokenProvider {
    /// Returns the user's current Bearer access token, or `nil` when no
    /// session exists / refresh failed. Implementations should rely on the
    /// underlying SDK for proactive refresh.
    func currentAccessToken() async -> String?
}

public struct SupabaseAuthTokenProvider: AuthTokenProvider {
    private let manager: SupabaseClientManager

    public init(manager: SupabaseClientManager = .shared) {
        self.manager = manager
    }

    public func currentAccessToken() async -> String? {
        try? await manager.auth.session.accessToken
    }
}
