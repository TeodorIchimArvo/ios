import Foundation

/// Domain projection of the backend ledger event type. Mirrors the
/// backend-core `TransactionType` spec but stays framework-free and
/// degrades gracefully: an unrecognised server value becomes
/// `.unknown(raw)` instead of throwing or crashing.
public enum WalletTransactionType: Hashable, Sendable {
    case investorDeposit
    case investorWithdrawal
    case investorRefund
    case investorDistribution
    case investmentAllocation
    case rewardsHold
    case spvTransfer
    case rentalIncome
    case spvExpense
    case distributionTransfer
    case platformFee
    case bankFee
    case bankFeeSettlement
    case rewardsGrant
    case rewardsReversal
    case rewardsSettlement
    case unknown(String)

    /// Builds the domain type from the backend raw value
    /// (e.g. `"INVESTOR_DEPOSIT"`).
    public init(raw: String) {
        switch raw.uppercased() {
        case "INVESTOR_DEPOSIT": self = .investorDeposit
        case "INVESTOR_WITHDRAWAL": self = .investorWithdrawal
        case "INVESTOR_REFUND": self = .investorRefund
        case "INVESTOR_DISTRIBUTION": self = .investorDistribution
        case "INVESTMENT_ALLOCATION": self = .investmentAllocation
        case "REWARDS_HOLD": self = .rewardsHold
        case "SPV_TRANSFER": self = .spvTransfer
        case "RENTAL_INCOME": self = .rentalIncome
        case "SPV_EXPENSE": self = .spvExpense
        case "DISTRIBUTION_TRANSFER": self = .distributionTransfer
        case "PLATFORM_FEE": self = .platformFee
        case "BANK_FEE": self = .bankFee
        case "BANK_FEE_SETTLEMENT": self = .bankFeeSettlement
        case "REWARDS_GRANT": self = .rewardsGrant
        case "REWARDS_REVERSAL": self = .rewardsReversal
        case "REWARDS_SETTLEMENT": self = .rewardsSettlement
        default: self = .unknown(raw)
        }
    }
}
