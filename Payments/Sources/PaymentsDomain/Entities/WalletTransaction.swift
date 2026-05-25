import CommonDomain
import Foundation

/// Display-friendly projection of a backend wallet-ledger row. Identity is
/// the backend `id`; all money flows through the project-wide `Amount`.
public struct WalletTransaction: Hashable, Sendable, Identifiable {
    public let id: UUID
    public let type: WalletTransactionType
    public let status: WalletTransactionStatus
    public let amount: Amount
    public let occurredAt: Date
    public let createdAt: Date
    public let transactionDescription: String?
    public let direction: WalletTransactionDirection

    public init(
        id: UUID,
        type: WalletTransactionType,
        status: WalletTransactionStatus,
        amount: Amount,
        occurredAt: Date,
        createdAt: Date,
        transactionDescription: String?,
        direction: WalletTransactionDirection
    ) {
        self.id = id
        self.type = type
        self.status = status
        self.amount = amount
        self.occurredAt = occurredAt
        self.createdAt = createdAt
        self.transactionDescription = transactionDescription
        self.direction = direction
    }

    /// How the transaction should be presented visually. Investment-related
    /// types render as `.investment`; everything else follows the money
    /// direction.
    public var visualCategory: WalletTransactionVisualCategory {
        switch type {
        case .investmentAllocation, .spvTransfer:
            return .investment
        default:
            return directionCategory
        }
    }

    private var directionCategory: WalletTransactionVisualCategory {
        switch direction {
        case .outgoing: return .outflow
        case .incoming: return .inflow
        }
    }
}
