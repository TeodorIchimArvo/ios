//
//  WalletKycStatusProviding.swift
//  Arvo
//
//  Abstraction the wallet ViewModel uses to read the signed-in user's
//  KYC status. Keeps `AuthService`/`DatabaseService` out of the View and
//  injectable into the ViewModel (no `.shared` in any type body).
//

import Foundation
import Networking

@MainActor
protocol WalletKycStatusProviding {
    func loadKycStatus() async -> KYCStatus?
}

@MainActor
struct DefaultWalletKycStatusProvider: WalletKycStatusProviding {
    private let authService: AuthService
    private let databaseService: DatabaseService

    /// `.shared` appears only as a signature default — the type body uses
    /// the injected instances, keeping this unit testable.
    init(authService: AuthService = .shared, databaseService: DatabaseService = .shared) {
        self.authService = authService
        self.databaseService = databaseService
    }

    func loadKycStatus() async -> KYCStatus? {
        guard let userId = authService.currentUser?.id else { return nil }
        do {
            let profile = try await databaseService.fetchProfile(userId: userId)
            return profile?.kycStatus
        } catch {
            print("⚠️ WalletKycStatusProvider: failed to load KYC status — \(error.localizedDescription)")
            return nil
        }
    }
}
