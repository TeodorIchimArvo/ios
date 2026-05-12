import Foundation
import Networking
import PaymentsInfrastructure

/// Builds a `TapCustomerProfile` from the authenticated session + the
/// fetched `Profile` row. The Tap Card SDK requires customer name + email +
/// phone in its config dict; this provider centralizes that lookup so view
/// code never has to know about the auth/database services.
struct TapCustomerProfileProvider {
    private let auth: AuthService
    private let database: DatabaseService

    init(auth: AuthService, database: DatabaseService) {
        self.auth = auth
        self.database = database
    }

    static func makeDefault() -> TapCustomerProfileProvider {
        TapCustomerProfileProvider(auth: .shared, database: .shared)
    }

    @MainActor
    func current() async throws -> TapCustomerProfile {
        guard let user = auth.currentUser else {
            throw NSError(domain: "TapCustomerProfileProvider", code: 1, userInfo: [NSLocalizedDescriptionKey: "Not authenticated"])
        }
        let userId = user.id
        let email = user.email
        let profile = try? await database.fetchProfile(userId: userId)
        return TapCustomerProfile(
            firstName: profile?.firstName ?? "Arvo",
            lastName: profile?.lastName ?? "User",
            email: email ?? "",
            phoneCountryCode: profile?.phonePrefix ?? "+971",
            phoneNumber: profile?.phoneNumber ?? ""
        )
    }
}
