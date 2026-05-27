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
            status: mapStatus(dto.status)
        )
    }

    // MARK: - Private

    private static func mapKind(_ kind: RewardsActivityItemKind) -> RewardActivityKind {
        switch kind {
        case .rewardEarned: return .earned
        case .rewardRefunded: return .refunded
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
}
