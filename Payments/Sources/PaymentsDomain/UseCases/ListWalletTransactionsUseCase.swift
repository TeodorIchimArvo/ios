import Foundation

public protocol ListWalletTransactionsUseCase: Sendable {
    func execute(limit: Int, page: Int) async throws -> WalletTransactionPage
}

public struct DefaultListWalletTransactionsUseCase: ListWalletTransactionsUseCase {
    private let repository: WalletTransactionRepository

    public init(repository: WalletTransactionRepository) {
        self.repository = repository
    }

    public func execute(limit: Int, page: Int) async throws -> WalletTransactionPage {
        try await repository.list(limit: limit, page: page)
    }
}
