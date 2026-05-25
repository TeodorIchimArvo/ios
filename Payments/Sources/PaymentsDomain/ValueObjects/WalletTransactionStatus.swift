import Foundation

/// Domain projection of the backend ledger event state. Mirrors the
/// backend-core `TransactionState` spec but stays framework-free and
/// degrades gracefully: an unrecognised server value becomes
/// `.unknown(raw)` instead of throwing or crashing.
public enum WalletTransactionStatus: Hashable, Sendable {
    case pending
    case completed
    case declined
    case failed
    case cancelled
    case reverted
    case deleted
    case unknown(String)

    /// Builds the domain status from the backend raw value
    /// (e.g. `"PENDING"`).
    public init(raw: String) {
        switch raw.uppercased() {
        case "PENDING": self = .pending
        case "COMPLETED": self = .completed
        case "DECLINED": self = .declined
        case "FAILED": self = .failed
        case "CANCELLED": self = .cancelled
        case "REVERTED": self = .reverted
        case "DELETED": self = .deleted
        default: self = .unknown(raw)
        }
    }
}
