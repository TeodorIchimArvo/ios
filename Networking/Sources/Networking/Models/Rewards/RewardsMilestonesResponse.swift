//
//  RewardsMilestonesResponse.swift
//  Networking
//
//  Mirrors `RewardsMilestonesResponse` and `MilestoneCategoryGroup` from
//  the Arvo backend-core OpenAPI spec — the payload returned by
//  `GET /rewards/milestones`. Each category bundles the user's progress
//  against every active tier for that bucket.
//

import Foundation

/// One category bucket with every active tier the user can pursue.
public struct MilestoneCategoryGroup: Codable, Hashable {
    public let category: AchievementCategory
    public let tiers: [MilestoneProgressResponse]

    public init(category: AchievementCategory, tiers: [MilestoneProgressResponse]) {
        self.category = category
        self.tiers = tiers
    }
}

/// Root payload for `GET /rewards/milestones` — every category × tier the
/// authenticated user can engage with, with their current progress.
public struct RewardsMilestonesResponse: Codable, Hashable {
    public let categories: [MilestoneCategoryGroup]

    public init(categories: [MilestoneCategoryGroup]) {
        self.categories = categories
    }
}
