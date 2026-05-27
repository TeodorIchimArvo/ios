import Foundation

/// How far the user is along a single milestone. `unit` distinguishes a
/// raw count (e.g. number of properties owned) from a currency value
/// (e.g. AED invested), so the UI can format the numbers correctly.
public struct MilestoneProgress: Hashable, Sendable {

    // MARK: - Properties

    /// The user's current value towards the milestone target.
    public let current: Decimal
    /// The value the user must reach to complete the milestone.
    public let target: Decimal
    /// Whether `current` and `target` are a raw count or a currency value.
    public let unit: MilestoneProgressUnit

    // MARK: - Lifecycle

    /// Creates a milestone progress snapshot.
    /// - Parameters:
    ///   - current: The user's current value towards the target.
    ///   - target: The value required to complete the milestone.
    ///   - unit: Whether the values are a count or a currency amount.
    public init(current: Decimal, target: Decimal, unit: MilestoneProgressUnit) {
        self.current = current
        self.target = target
        self.unit = unit
    }

    // MARK: - Public Methods

    /// Progress as a 0...1 fraction, safely clamped. Returns 0 when the
    /// target is zero or negative so the UI never divides by zero.
    public var ratio: Double {
        guard target > 0 else { return 0 }
        let currentValue = NSDecimalNumber(decimal: current).doubleValue
        let targetValue = NSDecimalNumber(decimal: target).doubleValue
        let raw = currentValue / targetValue
        return min(max(raw, 0), 1)
    }

    /// Whether the user has reached the milestone target. Returns `false`
    /// for a non-positive target so an unreachable milestone is never
    /// reported as completed.
    public var isCompleted: Bool {
        guard target > 0 else { return false }
        return current >= target
    }

    // MARK: - MilestoneProgressUnit

    /// Distinguishes a raw count from a currency value so the UI can pick
    /// the right number formatter.
    public enum MilestoneProgressUnit: String, Hashable, Sendable {
        /// A plain integer count (e.g. number of properties owned).
        case count
        /// A currency value (e.g. AED invested).
        case currency
    }
}
