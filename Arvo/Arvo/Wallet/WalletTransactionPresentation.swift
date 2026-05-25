//
//  WalletTransactionPresentation.swift
//  Arvo
//
//  Maps the framework-free `WalletTransaction` domain entity onto the
//  app-side `Transaction` presentation model the wallet UI renders.
//

import Foundation
import PaymentsDomain

extension Transaction {
    init(domain: WalletTransaction) {
        self.init(
            description: domain.transactionDescription ?? Self.fallbackDescription(for: domain.type),
            status: Self.status(for: domain.status),
            amount: String(domain.amount.majorUnitsValue),
            date: domain.occurredAt,
            iconType: Self.iconType(for: domain),
            transactionId: domain.id.uuidString,
            depositedFrom: nil,
            property: nil
        )
    }

    private static func status(for status: WalletTransactionStatus) -> TransactionStatus {
        switch status {
        case .pending: return .pending
        case .completed: return .completed
        case .declined: return .declined
        case .failed: return .failed
        case .cancelled: return .cancelled
        case .reverted: return .reverted
        case .deleted: return .deleted
        case .unknown: return .completed
        }
    }

    private static func iconType(for domain: WalletTransaction) -> TransactionType {
        switch domain.visualCategory {
        case .investment: return .investment
        case .inflow: return inflowIconType(for: domain.type)
        case .outflow: return outflowIconType(for: domain.type)
        }
    }

    private static func inflowIconType(for type: WalletTransactionType) -> TransactionType {
        switch type {
        case .rewardsGrant, .rewardsSettlement, .rewardsHold, .rewardsReversal:
            return .rewards
        case .investorRefund:
            return .refund
        case .investorDistribution, .distributionTransfer, .rentalIncome:
            return .distribution
        default:
            return .deposit
        }
    }

    private static func outflowIconType(for type: WalletTransactionType) -> TransactionType {
        switch type {
        case .platformFee, .bankFee, .bankFeeSettlement, .spvExpense:
            return .fee
        default:
            return .withdrawal
        }
    }

    private static func fallbackDescription(for type: WalletTransactionType) -> String {
        NSLocalizedString("wallet.tx.desc.\(descriptionKey(for: type))", comment: "")
    }

    /// Resolves to one of the seven localized fallback keys
    /// (`wallet.tx.desc.<key>`) that exist in `Localizable.strings`.
    private static func descriptionKey(for type: WalletTransactionType) -> String {
        switch type {
        case .investorDeposit: return "deposit"
        case .investorWithdrawal: return "withdrawal"
        case .investorRefund: return "refund"
        case .investmentAllocation, .spvTransfer: return "investment"
        case .investorDistribution, .distributionTransfer, .rentalIncome: return "distribution"
        case .rewardsHold, .rewardsGrant, .rewardsReversal, .rewardsSettlement: return "rewards"
        case .platformFee, .bankFee, .bankFeeSettlement, .spvExpense: return "fee"
        case .unknown: return "deposit"
        }
    }
}
