import Foundation

public protocol WalletTransactionRepository: Sendable {
    func list(limit: Int, page: Int) async throws -> WalletTransactionPage
}
