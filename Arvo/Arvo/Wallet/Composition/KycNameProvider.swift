//
//  KycNameProvider.swift
//  Arvo
//
//  Reads the user's first + last name from the authenticated Profile so
//  client-side flows (e.g. Add Bank Account) can validate that user-entered
//  names match the KYC record. Mirrors the lookup pattern used by
//  TapCustomerProfileProvider.
//

import Foundation
import Networking

struct KycNameProvider {
    private let auth: AuthService
    private let database: DatabaseService

    init(auth: AuthService, database: DatabaseService) {
        self.auth = auth
        self.database = database
    }

    static func makeDefault() -> KycNameProvider {
        KycNameProvider(auth: .shared, database: .shared)
    }

    /// Returns the user's full KYC name (`"First Last"`, single-spaced and
    /// trimmed). Empty string when the profile or its name fields are missing.
    /// Internal whitespace runs in either source field are collapsed so the
    /// comparison-side check can rely on canonical spacing.
    @MainActor
    func currentName() async -> String {
        guard let user = auth.currentUser else {
            return ""
        }
        let profile = try? await database.fetchProfile(userId: user.id)
        let parts = [profile?.firstName, profile?.lastName]
            .compactMap { $0 }
            .map { Self.normalizeWhitespace($0) }
            .filter { !$0.isEmpty }
        return parts.joined(separator: " ")
    }

    /// Trims leading/trailing whitespace and collapses any internal whitespace
    /// run (multiple spaces, tabs, NBSP, …) to a single space. Used so that
    /// "John  Doe" and "John\tDoe" compare equal to "John Doe".
    static func normalizeWhitespace(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        let components = trimmed.components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
        return components.joined(separator: " ")
    }
}
