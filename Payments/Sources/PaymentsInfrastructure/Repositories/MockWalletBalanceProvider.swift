import CommonDomain
import Foundation
import PaymentsDomain

/// Stand-in `WalletBalanceProvider` for v1 of the checkout flow — returns
/// fixed values until the backend exposes a balance endpoint and Networking
/// gains a real adapter. TODO: replace with a network-backed implementation.
public struct MockWalletBalanceProvider: WalletBalanceProvider {
    private let walletMinorUnits: Int64
    private let rewardsMinorUnits: Int64
    private let currency: String

    public init(
        walletMinorUnits: Int64 = 2_000_000, // 20,000 AED
        rewardsMinorUnits: Int64 = 10_000,   // 100 AED
        currency: String = "AED"
    ) {
        self.walletMinorUnits = walletMinorUnits
        self.rewardsMinorUnits = rewardsMinorUnits
        self.currency = currency
    }

    public func walletBalance() async throws -> Amount {
        Amount(minorUnits: walletMinorUnits, currency: currency)
    }

    public func rewardsBalance() async throws -> Amount {
        Amount(minorUnits: rewardsMinorUnits, currency: currency)
    }
}
