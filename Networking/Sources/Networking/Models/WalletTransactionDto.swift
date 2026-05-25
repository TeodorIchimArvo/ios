//
//  WalletTransactionDto.swift
//  Networking
//
//  Models for the backend-core paginated wallet transactions endpoint
//  (`GET /api/v1/wallet/transactions`). Distinct from the legacy
//  `LedgerTransaction` table-row model in Wallet.swift.
//

import CommonDTO
import Foundation

/// Mirrors the `TransactionType` enum from the backend-core spec.
/// All ledger event types the investor wallet may participate in.
public enum BackendTransactionType: String, Codable, Hashable {
    case investorDeposit = "INVESTOR_DEPOSIT"
    case investorWithdrawal = "INVESTOR_WITHDRAWAL"
    case investorRefund = "INVESTOR_REFUND"
    case investorDistribution = "INVESTOR_DISTRIBUTION"
    case investmentAllocation = "INVESTMENT_ALLOCATION"
    case rewardsHold = "REWARDS_HOLD"
    case spvTransfer = "SPV_TRANSFER"
    case rentalIncome = "RENTAL_INCOME"
    case spvExpense = "SPV_EXPENSE"
    case distributionTransfer = "DISTRIBUTION_TRANSFER"
    case platformFee = "PLATFORM_FEE"
    case bankFee = "BANK_FEE"
    case bankFeeSettlement = "BANK_FEE_SETTLEMENT"
    case rewardsGrant = "REWARDS_GRANT"
    case rewardsReversal = "REWARDS_REVERSAL"
    case rewardsSettlement = "REWARDS_SETTLEMENT"
}

/// Mirrors the `TransactionState` enum from the backend-core spec.
public enum BackendTransactionState: String, Codable, Hashable {
    case pending = "PENDING"
    case completed = "COMPLETED"
    case declined = "DECLINED"
    case failed = "FAILED"
    case cancelled = "CANCELLED"
    case reverted = "REVERTED"
    case deleted = "DELETED"
}

/// Direction of money movement from the investor wallet's perspective.
public enum WalletTransactionUserDirection: String, Codable, Hashable {
    case `in` = "IN"
    case out = "OUT"
}

/// Mirrors `WalletTransactionDto`.
public struct WalletTransactionDto: Codable, Hashable {
    public let id: UUID
    public let type: BackendTransactionType
    public let status: BackendTransactionState
    public let amount: MoneyValue
    public let occurredAt: Date
    public let createdAt: Date
    public let description: String?
    public let userDirection: WalletTransactionUserDirection

    public init(
        id: UUID,
        type: BackendTransactionType,
        status: BackendTransactionState,
        amount: MoneyValue,
        occurredAt: Date,
        createdAt: Date,
        description: String?,
        userDirection: WalletTransactionUserDirection
    ) {
        self.id = id
        self.type = type
        self.status = status
        self.amount = amount
        self.occurredAt = occurredAt
        self.createdAt = createdAt
        self.description = description
        self.userDirection = userDirection
    }
}

/// Mirrors `GetWalletTransactionsResponse`.
public struct GetWalletTransactionsResponse: Codable, Hashable {
    public let items: [WalletTransactionDto]
    public let limit: Int
    public let page: Int
    public let totalCount: Int
    public let totalPages: Int

    public init(items: [WalletTransactionDto], limit: Int, page: Int, totalCount: Int, totalPages: Int) {
        self.items = items
        self.limit = limit
        self.page = page
        self.totalCount = totalCount
        self.totalPages = totalPages
    }
}
