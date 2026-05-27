//
//  RewardsSnapshotMapper.swift
//  RewardsInfrastructure
//
//  Projects the wire `RewardsMeResponse` into the domain `RewardsSnapshot`
//  aggregate — balance, next milestones, and the active referral code.
//

import CommonDTO
import CommonDomain
import Foundation
import Networking
import RewardsDomain

enum RewardsSnapshotMapper {

    /// Build a domain snapshot from one `/rewards/me` payload.
    static func map(_ response: RewardsMeResponse) -> RewardsSnapshot {
        RewardsSnapshot(
            amount: Amount(response.availableRewardsBalance),
            nextMilestones: response.nextMilestones.compactMap(MilestoneMapper.map),
            referralCode: pickActiveReferralCode(from: response.referralCodes)
        )
    }

    // MARK: - Private

    /// Pick the user's currently active referral code. The backend may
    /// expose multiple codes (with `state` ∈ {ACTIVE, DELETED}); the
    /// design only consumes one, so we return the first ACTIVE entry the
    /// server returned. (No client-side reordering — the backend already
    /// picks a canonical order; imposing our own would mask any future
    /// "primary" semantics the server adds.)
    private static func pickActiveReferralCode(
        from codes: [ReferralCodeResponse]
    ) -> ReferralCode? {
        guard let first = codes.first(where: { $0.state == .active }) else { return nil }
        return ReferralCode(id: first.id, value: first.value, isActive: true)
    }
}
