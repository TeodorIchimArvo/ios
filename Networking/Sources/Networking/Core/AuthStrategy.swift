//
//  AuthStrategy.swift
//  Networking
//
//  Declares how a request should be authenticated. The client resolves the
//  concrete header values from this and the `API` selector.
//

import Foundation

public enum AuthStrategy: Hashable, Sendable {
    /// No `Authorization` header is sent. Used for public endpoints
    /// (e.g. `GET /terms/current`).
    case none

    /// Supabase anon key. For Supabase APIs the client also injects the
    /// `apikey` header. Used during sign-up before the user has a session.
    case anon

    /// Authenticated user — Bearer session access token from Supabase Auth.
    /// For Supabase APIs the client also injects the `apikey` header.
    case user
}
