import CommonDomain
import Foundation

/// Aggregate root for the user's rewards-side state, sourced from one
/// `GET /rewards/me` call. Carries the spendable balance, the next
/// unachieved milestone tier per category (the carousel data source), and
/// the user's currently active referral code. Colocated so the iOS client
/// only hits `/rewards/me` once per refresh — three independent ports
/// would each fire the same request.
///
/// Identity is implicit (one snapshot per authenticated user); only the
/// fields vary over time.
public struct RewardsSnapshot: Hashable, Sendable {

    // MARK: - Properties

    /// The spendable rewards amount.
    public let amount: Amount
    /// The next unachieved milestone tier per category. Empty when the
    /// user has completed every active tier or is unverified.
    public let nextMilestones: [Milestone]
    /// The currently active referral code, or nil when the user has no
    /// redeemable code.
    public let referralCode: ReferralCode?

    /// Neutral default for loading and error states: zero balance, no
    /// milestones, no referral code.
    public static let empty: RewardsSnapshot = RewardsSnapshot(
        amount: .zero,
        nextMilestones: [],
        referralCode: nil
    )

    // MARK: - Lifecycle

    /// Creates a rewards snapshot.
    /// - Parameters:
    ///   - amount: The spendable rewards amount.
    ///   - nextMilestones: The next unachieved milestone tier per category.
    ///   - referralCode: The currently active referral code, or nil.
    public init(amount: Amount, nextMilestones: [Milestone], referralCode: ReferralCode?) {
        self.amount = amount
        self.nextMilestones = nextMilestones
        self.referralCode = referralCode
    }
}
