import Foundation
import Networking
import PaymentsDomain

public struct NetworkWalletTransactionRepository: WalletTransactionRepository {
    private let client: NetworkClient

    public init(client: NetworkClient) {
        self.client = client
    }

    public func list(limit: Int, page: Int) async throws -> WalletTransactionPage {
        let response = try await client.request(
            request: ListWalletTransactionsEndpoint(limit: limit, page: page),
            responseType: GetWalletTransactionsResponse.self
        )
        return WalletTransactionMapper.toDomain(response)
    }
}
