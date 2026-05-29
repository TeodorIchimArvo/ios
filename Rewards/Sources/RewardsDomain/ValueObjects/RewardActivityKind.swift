import Foundation

/// What kind of rewards-ledger event happened. `investmentApplied` is when
/// an order consumed rewards (the design labels this row as "Funded").
public enum RewardActivityKind: String, Hashable, Sendable {
    /// The user earned rewards (e.g. completing a milestone).
    case earned
    /// Rewards were returned to the user (e.g. a cancelled order).
    case refunded
    /// An order consumed rewards; the design labels this row "Funded".
    case investmentApplied
    /// Rewards were spent by the user (backend `REWARD_SPENT`).
    case spent
}
