//
//  MilestoneProgressResponse.swift
//  Networking
//
//  Mirrors `MilestoneProgressResponse` and `AchievementCategory` from the
//  Arvo backend-core OpenAPI spec. Used by both `RewardsMeResponse.nextMilestones`
//  (next-unachieved tier per category) and `RewardsMilestonesResponse`
//  (full per-category grid).
//

import CommonDTO
import Foundation

/// Achievement bucket a milestone belongs to. Matches `AchievementCategory`
/// in the spec.
public enum AchievementCategory: String, Codable, Hashable {
    case referrals = "REFERRALS"
    case propertiesInvested = "PROPERTIES_INVESTED"
    case cashInvested = "CASH_INVESTED"
}

/// One milestone tier with the user's current progress against it. The four
/// nullable fields are split by unit: count-based categories
/// (`REFERRALS`, `PROPERTIES_INVESTED`) populate `thresholdCount` /
/// `currentCount` and leave the amount fields nil; currency-based
/// (`CASH_INVESTED`) does the inverse.
public struct MilestoneProgressResponse: Codable, Hashable {
    public let category: AchievementCategory
    public let tier: Int
    public let name: String
    public let thresholdCount: Int64?
    public let thresholdAmount: MoneyValue?
    public let currentCount: Int64?
    public let currentAmount: MoneyValue?
    public let rewardAmount: MoneyValue
    public let achieved: Bool

    public init(
        category: AchievementCategory,
        tier: Int,
        name: String,
        thresholdCount: Int64?,
        thresholdAmount: MoneyValue?,
        currentCount: Int64?,
        currentAmount: MoneyValue?,
        rewardAmount: MoneyValue,
        achieved: Bool
    ) {
        self.category = category
        self.tier = tier
        self.name = name
        self.thresholdCount = thresholdCount
        self.thresholdAmount = thresholdAmount
        self.currentCount = currentCount
        self.currentAmount = currentAmount
        self.rewardAmount = rewardAmount
        self.achieved = achieved
    }
}
