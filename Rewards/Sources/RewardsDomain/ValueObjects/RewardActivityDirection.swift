import Foundation

/// The flow direction of a rewards-activity ledger event. Maps backend
/// `IN` / `OUT` tokens to domain-idiomatic names; raw values are not
/// preserved because the mapping is the infrastructure layer's concern.
public enum RewardActivityDirection: Sendable, Hashable {

    /// Rewards are flowing into the user's balance (e.g. earned, refunded).
    case incoming

    /// Rewards are flowing out of the user's balance (e.g. spent, applied).
    case outgoing
}
