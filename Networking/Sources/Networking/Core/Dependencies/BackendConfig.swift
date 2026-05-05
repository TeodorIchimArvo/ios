//
//  BackendConfig.swift
//  Networking
//
//  Abstract over `SupabaseConfig` so the request builder and auth interceptor
//  can be tested without touching the real plist-backed singleton.
//

import Foundation

public protocol BackendConfig {
    /// Base URL of the Supabase project (no trailing slash, no `/functions/v1`).
    var supabaseURL: String { get }

    /// Base URL of the Arvo backend-core (Fly.dev), no trailing slash.
    var backendCoreURL: String { get }

    /// Supabase anon key — bearer for `.anon` auth, value of the `apikey`
    /// header for any Supabase Edge call.
    var supabaseAnonKey: String { get }
}

extension SupabaseConfig: BackendConfig {}
