//
//  RewardsActivityItemMapper.swift
//  RewardsInfrastructure
//
//  Translates one wire-format `RewardsActivityItemResponse` into the
//  domain `RewardActivity`. Server already merges grant lifecycle events
//  with rewards-consuming investments into a single chronological list, so
//  the mapper is a thin per-field translation — no merge, no sort, no
//  client-side state.
//

import CommonDomain
import Foundation
import Networking
import RewardsDomain

enum RewardsActivityItemMapper {

    /// Map a single wire item to its domain shape.
    static func map(_ dto: RewardsActivityItemResponse) -> RewardActivity {
        RewardActivity(
            id: dto.id,
            kind: mapKind(dto.kind),
            title: dto.title,
            occurredAt: dto.occurredAt,
            amount: Amount(dto.amount),
            status: mapStatus(dto.status),
            direction: mapDirection(dto.direction),
            transactionId: dto.transactionId,
            orderId: dto.orderId,
            reason: dto.reason.flatMap(mapReason),
            milestone: dto.milestone.flatMap(mapMilestone),
            relatedProperties: (dto.relatedProperties ?? []).map(mapRelatedProperty),
            investmentId: dto.investmentId
        )
    }

    // MARK: - Private

    private static func mapKind(_ kind: RewardsActivityItemKind) -> RewardActivityKind {
        switch kind {
        case .rewardEarned: return .earned
        case .rewardRefunded: return .refunded
        case .rewardSpent: return .spent
        case .investment: return .investmentApplied
        }
    }

    private static func mapStatus(_ status: RewardsActivityItemStatus) -> RewardActivityStatus {
        switch status {
        case .pending: return .pending
        case .funded: return .funded
        case .completed: return .completed
        case .refunded: return .refunded
        }
    }

    private static func mapDirection(_ direction: RewardsActivityDirection) -> RewardActivityDirection {
        switch direction {
        case .incoming: return .incoming
        case .outgoing: return .outgoing
        }
    }

    private static func mapReason(_ reason: RewardsActivityReason) -> RewardActivityReason {
        switch reason {
        case .referral: return .referral
        case .achievement: return .achievement
        case .manual: return .manual
        }
    }

    /// Maps a DTO milestone to the domain `RewardActivityMilestoneInfo`.
    /// Returns `nil` when the category token is unrecognised or the tier
    /// integer is outside the supported 1–4 range — same defensive strategy
    /// used by `MilestoneMapper`.
    private static func mapMilestone(_ dto: RewardsActivityMilestone) -> RewardActivityMilestoneInfo? {
        guard let category = MilestoneCategory(backendRaw: dto.category.rawValue) else {
            return nil
        }
        guard let tier = MilestoneTier(rawValue: dto.tier) else {
            return nil
        }
        return RewardActivityMilestoneInfo(
            category: category,
            tier: tier,
            name: dto.name
        )
    }

    private static func mapRelatedProperty(
        _ dto: RewardsActivityRelatedProperty
    ) -> RewardActivityRelatedProperty {
        RewardActivityRelatedProperty(
            id: dto.id,
            name: dto.name,
            bedsCount: dto.bedsCount,
            sqMeters: dto.sqMeters
        )
    }
}
