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

/// Discriminator for one activity row. `INVESTMENT` indicates that a
/// rewards-paid order moved funds off the rewards wallet; the other two
/// values are grant lifecycle events.
public enum RewardsActivityItemKind: String, Codable, Hashable {
    case rewardEarned = "REWARD_EARNED"
    case rewardRefunded = "REWARD_REFUNDED"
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

/// One row of the rewards activity feed. `id` is a free-form string (NOT
/// necessarily a UUID — `INVESTMENT` rows use the order id which may be a
/// non-UUID identifier).
public struct RewardsActivityItemResponse: Codable, Hashable {
    public let id: String
    public let kind: RewardsActivityItemKind
    public let title: String
    public let amount: MoneyValue
    public let status: RewardsActivityItemStatus
    public let occurredAt: Date

    public init(
        id: String,
        kind: RewardsActivityItemKind,
        title: String,
        amount: MoneyValue,
        status: RewardsActivityItemStatus,
        occurredAt: Date
    ) {
        self.id = id
        self.kind = kind
        self.title = title
        self.amount = amount
        self.status = status
        self.occurredAt = occurredAt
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
}
