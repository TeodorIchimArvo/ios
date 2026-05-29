import CommonDomain
import Foundation

/// One row in the user-facing rewards activity ledger. Identity is the
/// backend id; the kind/status pair drives both copy and pill colour in
/// the UI.
public struct RewardActivity: Hashable, Sendable, Identifiable {

    // MARK: - Properties

    /// The backend id that uniquely identifies this ledger row. Free-form
    /// string because the backend mints `INVESTMENT`-kind rows with order
    /// ids that are not necessarily UUIDs.
    public let id: String
    /// What kind of rewards event this row represents.
    public let kind: RewardActivityKind
    /// The user-facing title shown on the activity row.
    public let title: String
    /// When the event occurred.
    public let occurredAt: Date
    /// The reward amount affected by the event.
    public let amount: Amount
    /// The display status that drives the row's pill styling.
    public let status: RewardActivityStatus
    /// Whether rewards are flowing in to or out of the user's balance.
    public let direction: RewardActivityDirection
    /// The backend transaction identifier for this ledger event.
    public let transactionId: UUID
    /// The order to open for `.investmentApplied` rows — used to fetch the
    /// order detail. Distinct from `id`, which may be a non-UUID string.
    public let orderId: UUID?
    /// The business reason the rewards were granted, if known.
    public let reason: RewardActivityReason?
    /// Milestone snapshot when the row was triggered by an achievement.
    public let milestone: RewardActivityMilestoneInfo?
    /// Snapshots of the properties associated with this event. Empty when none.
    public let relatedProperties: [RewardActivityRelatedProperty]
    /// The investment order that originated this event, if applicable.
    public let investmentId: UUID?

    // MARK: - Lifecycle

    /// Creates a rewards activity row.
    /// - Parameters:
    ///   - id: The backend id.
    ///   - kind: The kind of rewards event.
    ///   - title: The user-facing title.
    ///   - occurredAt: When the event occurred.
    ///   - amount: The reward amount affected.
    ///   - status: The display status of the row.
    ///   - direction: Whether rewards flow in to or out of the user's balance.
    ///   - transactionId: The backend transaction identifier.
    ///   - orderId: The order to open for `.investmentApplied` rows.
    ///   - reason: The business reason the rewards were granted, if known.
    ///   - milestone: Milestone info when the row was triggered by an achievement.
    ///   - relatedProperties: Snapshots of the properties associated with this event.
    ///   - investmentId: The investment order that originated this event.
    public init(
        id: String,
        kind: RewardActivityKind,
        title: String,
        occurredAt: Date,
        amount: Amount,
        status: RewardActivityStatus,
        direction: RewardActivityDirection,
        transactionId: UUID,
        orderId: UUID? = nil,
        reason: RewardActivityReason? = nil,
        milestone: RewardActivityMilestoneInfo? = nil,
        relatedProperties: [RewardActivityRelatedProperty] = [],
        investmentId: UUID? = nil
    ) {
        self.id = id
        self.kind = kind
        self.title = title
        self.occurredAt = occurredAt
        self.amount = amount
        self.status = status
        self.direction = direction
        self.transactionId = transactionId
        self.orderId = orderId
        self.reason = reason
        self.milestone = milestone
        self.relatedProperties = relatedProperties
        self.investmentId = investmentId
    }
}
