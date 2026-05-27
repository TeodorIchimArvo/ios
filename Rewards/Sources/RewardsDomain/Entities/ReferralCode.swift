import Foundation

/// A user's personal referral code. The UI layer is responsible for any
/// human-readable share copy / deep links — the entity carries only the
/// raw value and identity.
public struct ReferralCode: Hashable, Sendable, Identifiable {

    // MARK: - Properties

    /// The backend row id that uniquely identifies this code.
    public let id: UUID
    /// The referral code string the user shares with others.
    public let value: String
    /// Whether the code is currently active and redeemable.
    public let isActive: Bool

    // MARK: - Lifecycle

    /// Creates a referral code.
    /// - Parameters:
    ///   - id: The backend row id.
    ///   - value: The referral code string.
    ///   - isActive: Whether the code is currently redeemable.
    public init(id: UUID, value: String, isActive: Bool) {
        self.id = id
        self.value = value
        self.isActive = isActive
    }
}
