import CommonDomain
import Foundation
import Networking
import PaymentsDomain

enum WalletTransactionMapper {
    static func toDomain(_ response: GetWalletTransactionsResponse) -> WalletTransactionPage {
        WalletTransactionPage(
            items: response.items.map(toDomain),
            page: response.page,
            totalPages: response.totalPages,
            totalCount: response.totalCount,
            limit: response.limit
        )
    }

    private static func toDomain(_ dto: WalletTransactionDto) -> WalletTransaction {
        WalletTransaction(
            id: dto.id,
            type: WalletTransactionType(raw: dto.type.rawValue),
            status: WalletTransactionStatus(raw: dto.status.rawValue),
            amount: Amount(minorUnits: dto.amount.minorAmount, currency: dto.amount.currency),
            occurredAt: dto.occurredAt,
            createdAt: dto.createdAt,
            transactionDescription: dto.description,
            direction: WalletTransactionDirection(raw: dto.userDirection.rawValue)
        )
    }
}
