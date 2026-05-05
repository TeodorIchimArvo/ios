//
//  API.swift
//  Networking
//
//  Identifies which Arvo backend a request targets. The `DefaultNetworkClient`
//  uses this to resolve the base URL and the auth header layout.
//

import Foundation

public enum API: Hashable, Sendable {
    /// Supabase Edge Functions, served at `{supabaseURL}/functions/v1/`.
    /// Requires the Supabase `apikey` header in addition to `Authorization`.
    case supabaseEdge

    /// Arvo backend-core (Fly.dev), served at `{backendCoreURL}`.
    /// Uses only `Authorization: Bearer {sessionAccessToken}` — no apikey.
    case backendCore
}
