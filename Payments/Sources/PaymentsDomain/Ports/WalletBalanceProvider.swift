import CommonDomain
import Foundation

/// Read-only access to the user's wallet and rewards balances. The checkout
/// sheet uses these for the picker rows and the rewards toggle.
public protocol WalletBalanceProvider: Sendable {
    func walletBalance() async throws -> Amount
    func rewardsBalance() async throws -> Amount
}
