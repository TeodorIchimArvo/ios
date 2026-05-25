import Foundation

/// Direction of money movement from the investor wallet's perspective.
public enum WalletTransactionDirection: Hashable, Sendable {
    case incoming
    case outgoing

    /// Maps the backend `userDirection` raw value (`"IN"` / `"OUT"`).
    /// Any unrecognised value is treated as `.incoming` so a new server
    /// direction never crashes the list.
    public init(raw: String) {
        switch raw.uppercased() {
        case "OUT": self = .outgoing
        default: self = .incoming
        }
    }
}
