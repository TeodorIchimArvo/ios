import Foundation

/// The business reason that caused a rewards-activity event. Present on
/// most `earned` rows; absent on investment-applied and spent rows.
public enum RewardActivityReason: Sendable, Hashable {

    /// Rewards granted for referring a new user to the platform.
    case referral

    /// Rewards granted for completing a milestone achievement.
    case achievement

    /// Rewards adjusted manually by the operations team.
    case manual
}
