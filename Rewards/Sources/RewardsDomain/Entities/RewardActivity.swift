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

    // MARK: - Lifecycle

    /// Creates a rewards activity row.
    /// - Parameters:
    ///   - id: The backend id.
    ///   - kind: The kind of rewards event.
    ///   - title: The user-facing title.
    ///   - occurredAt: When the event occurred.
    ///   - amount: The reward amount affected.
    ///   - status: The display status of the row.
    public init(
        id: String,
        kind: RewardActivityKind,
        title: String,
        occurredAt: Date,
        amount: Amount,
        status: RewardActivityStatus
    ) {
        self.id = id
        self.kind = kind
        self.title = title
        self.occurredAt = occurredAt
        self.amount = amount
        self.status = status
    }
}
