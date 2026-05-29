//
//  RewardsActivityResponse.swift
//  Networking
//
//  Mirrors `RewardsActivityResponse` and `RewardsActivityItemResponse` from
//  the Arvo backend-core OpenAPI spec — the paginated chronological feed
//  returned by `GET /rewards/transactions`. The server pre-merges reward
//  grants ("Rewards Earned" / "Rewards Refunded") with rewards-consuming
//  property investments into a single ordered list, so the client no longer
//  needs to call the wallet/orders endpoint to assemble the activity feed.
//

import CommonDTO
import Foundation

// MARK: - Enums

/// Discriminator for one activity row. `INVESTMENT` indicates that a
/// rewards-paid order moved funds off the rewards wallet; the other values
/// are grant lifecycle events.
public enum RewardsActivityItemKind: String, Codable, Hashable {
    case rewardEarned = "REWARD_EARNED"
    case rewardRefunded = "REWARD_REFUNDED"
    case rewardSpent = "REWARD_SPENT"
    case investment = "INVESTMENT"
}

/// Lifecycle/state of an activity row. `FUNDED` is only used for the
/// `INVESTMENT` kind; the other three values flow from grant lifecycle.
public enum RewardsActivityItemStatus: String, Codable, Hashable {
    case pending = "PENDING"
    case funded = "FUNDED"
    case completed = "COMPLETED"
    case refunded = "REFUNDED"
}

/// Money-flow direction from the user's rewards wallet perspective.
/// `incoming` means funds arrived; `outgoing` means funds left.
public enum RewardsActivityDirection: String, Codable, Hashable {
    case incoming = "IN"
    case outgoing = "OUT"
}

/// Originating reason for a `REWARD_EARNED` item.
/// Present only on items with `kind == .rewardEarned`.
public enum RewardsActivityReason: String, Codable, Hashable {
    case referral = "REFERRAL"
    case achievement = "ACHIEVEMENT"
    case manual = "MANUAL"
}

// MARK: - Nested Models

/// The milestone that triggered a `REWARD_EARNED` item with `reason == .achievement`.
/// `AchievementCategory` is defined in `MilestoneProgressResponse.swift` and reused here.
public struct RewardsActivityMilestone: Codable, Hashable {
    public let category: AchievementCategory
    public let tier: Int
    public let name: String

    public init(category: AchievementCategory, tier: Int, name: String) {
        self.category = category
        self.tier = tier
        self.name = name
    }
}

/// Slim property reference attached to `REWARD_REFUNDED` and `INVESTMENT` items.
public struct RewardsActivityRelatedProperty: Codable, Hashable {
    public let id: UUID
    public let name: String
    public let bedsCount: Int
    public let sqMeters: Double

    public init(id: UUID, name: String, bedsCount: Int, sqMeters: Double) {
        self.id = id
        self.name = name
        self.bedsCount = bedsCount
        self.sqMeters = sqMeters
    }
}

// MARK: - Activity Item

/// One row of the rewards activity feed. `id` is a free-form string (NOT
/// necessarily a UUID — `INVESTMENT` rows use the order id which may be a
/// non-UUID identifier).
public struct RewardsActivityItemResponse: Codable, Hashable {
    public let id: String
    public let kind: RewardsActivityItemKind
    public let title: String
    public let amount: MoneyValue
    public let direction: RewardsActivityDirection
    public let status: RewardsActivityItemStatus
    public let occurredAt: Date
    /// The UUID of the underlying entity that backs this item: the reward
    /// grant for `REWARD_EARNED`, the investment for `INVESTMENT` and
    /// `REWARD_REFUNDED`.
    public let transactionId: UUID
    /// The order to open for `INVESTMENT` items. This is the value to fetch
    /// `GET /api/v1/orders/{orderId}` with — distinct from the free-form `id`.
    /// Present only on `INVESTMENT` items.
    public let orderId: UUID?
    /// Present only on `REWARD_EARNED` items.
    public let reason: RewardsActivityReason?
    /// Present only on `REWARD_EARNED` items with `reason == .achievement`.
    public let milestone: RewardsActivityMilestone?
    /// Present on `REWARD_REFUNDED` and `INVESTMENT` items.
    public let investmentId: UUID?
    /// Properties associated with this item. Present (possibly multiple) on
    /// `REWARD_REFUNDED` and `INVESTMENT` items; absent on grant rows. Optional
    /// at the wire layer so a row without the key still decodes.
    public let relatedProperties: [RewardsActivityRelatedProperty]?

    public init(
        id: String,
        kind: RewardsActivityItemKind,
        title: String,
        amount: MoneyValue,
        direction: RewardsActivityDirection,
        status: RewardsActivityItemStatus,
        occurredAt: Date,
        transactionId: UUID,
        orderId: UUID? = nil,
        reason: RewardsActivityReason? = nil,
        milestone: RewardsActivityMilestone? = nil,
        investmentId: UUID? = nil,
        relatedProperties: [RewardsActivityRelatedProperty]? = nil
    ) {
        self.id = id
        self.kind = kind
        self.title = title
        self.amount = amount
        self.direction = direction
        self.status = status
        self.occurredAt = occurredAt
        self.transactionId = transactionId
        self.orderId = orderId
        self.reason = reason
        self.milestone = milestone
        self.investmentId = investmentId
        self.relatedProperties = relatedProperties
    }
}

/// Paginated envelope around `RewardsActivityItemResponse`. Page indices
/// are 1-based; `totalPages == 0` only when `totalCount == 0`.
public struct RewardsActivityResponse: Codable, Hashable {
    public let items: [RewardsActivityItemResponse]
    public let limit: Int
    public let page: Int
    public let totalCount: Int
    public let totalPages: Int

    public init(
        items: [RewardsActivityItemResponse],
        limit: Int,
        page: Int,
        totalCount: Int,
        totalPages: Int
    ) {
        self.items = items
        self.limit = limit
        self.page = page
        self.totalCount = totalCount
        self.totalPages = totalPages
    }

    private enum CodingKeys: String, CodingKey {
        case items, limit, page, totalCount, totalPages
    }

    /// Decodes the page leniently: a single malformed `items` row is skipped
    /// rather than failing the entire feed. Decoding a paginated feed is a
    /// system boundary — one row the backend emits without a now-required
    /// field (or in an unknown shape) must not blank out every other reward in
    /// the list. The envelope counts still decode strictly.
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let rawItems = try container.decode([FailableActivityItem].self, forKey: .items)
        self.items = rawItems.compactMap(\.value)
        self.limit = try container.decode(Int.self, forKey: .limit)
        self.page = try container.decode(Int.self, forKey: .page)
        self.totalCount = try container.decode(Int.self, forKey: .totalCount)
        self.totalPages = try container.decode(Int.self, forKey: .totalPages)
    }
}

/// Decodes a single activity row, capturing any decode failure as `nil` so one
/// malformed row can't fail the whole page.
private struct FailableActivityItem: Decodable {
    let value: RewardsActivityItemResponse?

    init(from decoder: Decoder) throws {
        value = try? RewardsActivityItemResponse(from: decoder)
    }
}
