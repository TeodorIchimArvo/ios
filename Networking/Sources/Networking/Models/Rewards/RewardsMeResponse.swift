//
//  RewardsMeResponse.swift
//  Networking
//
//  Mirrors the `RewardsMeResponse` schema from the Arvo backend-core OpenAPI
//  spec — the payload returned by `GET /rewards/me`. Field names match the
//  spec exactly (camelCase, no CodingKeys remap).
//

import CommonDTO
import Foundation

/// State of a referral code in the user's wallet.
public enum ReferralCodeState: String, Codable, Hashable {
    case active = "ACTIVE"
    case deleted = "DELETED"
}

/// Mirrors `RewardsExpirySummaryResponse` — the soonest expiry timestamp
/// across the user's outstanding reward grants. `nil` when nothing is due
/// to expire (or the user has no grants at all).
public struct RewardsExpirySummaryResponse: Codable, Hashable {
    public let expiresAt: Date?

    public init(expiresAt: Date?) {
        self.expiresAt = expiresAt
    }
}

/// Mirrors `ReferralCodeResponse` — a single referral code the user can share.
public struct ReferralCodeResponse: Codable, Hashable {
    public let id: UUID
    public let value: String
    public let state: ReferralCodeState

    public init(id: UUID, value: String, state: ReferralCodeState) {
        self.id = id
        self.value = value
        self.state = state
    }
}

/// Mirrors `ReferralRewardSummaryResponse` — aggregated counters across all
/// reward grants the user has earned by referring others.
public struct ReferralRewardSummaryResponse: Codable, Hashable {
    public let pendingGrantCount: Int64
    public let pendingAmount: MoneyValue
    public let completedGrantCount: Int64
    public let completedAmount: MoneyValue

    public init(
        pendingGrantCount: Int64,
        pendingAmount: MoneyValue,
        completedGrantCount: Int64,
        completedAmount: MoneyValue
    ) {
        self.pendingGrantCount = pendingGrantCount
        self.pendingAmount = pendingAmount
        self.completedGrantCount = completedGrantCount
        self.completedAmount = completedAmount
    }
}

/// Mirrors `RewardsMeResponse` — root payload for `GET /rewards/me`.
///
/// `nextMilestones` is the authoritative source for the Rewards tab's
/// "Next Milestone" carousel — one entry per category, picking the
/// lowest unachieved tier. The full per-category grid lives at
/// `GET /rewards/milestones`.
public struct RewardsMeResponse: Codable, Hashable {
    public let availableRewardsBalance: MoneyValue
    public let expiry: RewardsExpirySummaryResponse
    public let referralCodes: [ReferralCodeResponse]
    public let redeemedReferralCode: Bool
    public let referralSummary: ReferralRewardSummaryResponse
    public let nextMilestones: [MilestoneProgressResponse]

    public init(
        availableRewardsBalance: MoneyValue,
        expiry: RewardsExpirySummaryResponse,
        referralCodes: [ReferralCodeResponse],
        redeemedReferralCode: Bool,
        referralSummary: ReferralRewardSummaryResponse,
        nextMilestones: [MilestoneProgressResponse]
    ) {
        self.availableRewardsBalance = availableRewardsBalance
        self.expiry = expiry
        self.referralCodes = referralCodes
        self.redeemedReferralCode = redeemedReferralCode
        self.referralSummary = referralSummary
        self.nextMilestones = nextMilestones
    }
}
