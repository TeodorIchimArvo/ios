//
//  MilestoneMapper.swift
//  RewardsInfrastructure
//
//  Translates wire-format `MilestoneProgressResponse` (used by both
//  `/rewards/me.nextMilestones` and `/rewards/milestones`) into the domain
//  `Milestone` aggregate. Returns nil for milestones the iOS client can't
//  meaningfully render — currently any tier outside 1–4 or any category
//  it doesn't yet model (see `MilestoneCategory.init(backendRaw:)`).
//
//  The server is the sole source for milestones — there is no client-side
//  catalogue or merge layer. Identity is synthesised from `(category, tier)`
//  via `MilestoneIdentitySynthesizer` so the `Milestone.id` stays stable
//  across decodes, which SwiftUI list identity (cell reuse, animations,
//  per-row state) depends on.
//

import CommonDTO
import CommonDomain
import Foundation
import Networking
import RewardsDomain

enum MilestoneMapper {

    // MARK: - Single milestone

    /// Map one DTO into a `Milestone`. Returns nil when the category
    /// token is unknown or the tier is outside the supported 1–4 range.
    static func map(_ dto: MilestoneProgressResponse) -> Milestone? {
        guard let category = MilestoneCategory(backendRaw: dto.category.rawValue) else {
            #if DEBUG
            print("⚠️ MilestoneMapper: unknown category '\(dto.category.rawValue)' — dropping")
            #endif
            return nil
        }
        guard let tier = MilestoneTier(rawValue: dto.tier) else {
            // TODO: relax once backend exposes tier 5+ — would currently
            // be silently dropped by this guard.
            #if DEBUG
            print("⚠️ MilestoneMapper: tier '\(dto.tier)' outside supported 1–4 range — dropping")
            #endif
            return nil
        }
        let progress = makeProgress(category: dto.category, dto: dto)
        let status = makeStatus(achieved: dto.achieved, progress: progress)
        return Milestone(
            id: MilestoneIdentitySynthesizer.synthesize(category: category, tier: dto.tier),
            category: category,
            tier: tier,
            title: dto.name,
            progress: progress,
            rewardAmount: Amount(dto.rewardAmount),
            status: status
        )
    }

    // MARK: - Collection

    /// Flatten the per-category grid response into a flat `[Milestone]`,
    /// dropping any tier the per-row mapper rejects. Preserves backend
    /// order (categories outer, tiers inner).
    static func map(_ response: RewardsMilestonesResponse) -> [Milestone] {
        response.categories.flatMap { group in
            group.tiers.compactMap(Self.map)
        }
    }

    // MARK: - Private

    private static func makeProgress(
        category: AchievementCategory,
        dto: MilestoneProgressResponse
    ) -> MilestoneProgress {
        switch category {
        case .cashInvested:
            return MilestoneProgress(
                current: majorUnits(dto.currentAmount),
                target: majorUnits(dto.thresholdAmount),
                unit: .currency
            )
        case .referrals, .propertiesInvested:
            return MilestoneProgress(
                current: Decimal(dto.currentCount ?? 0),
                target: Decimal(dto.thresholdCount ?? 0),
                unit: .count
            )
        }
    }

    /// Convert an optional minor-unit `MoneyValue` into the major-unit
    /// `Decimal` that `MilestoneProgress` expects when its unit is
    /// `.currency`. Null treated as zero so partial null/present matrices
    /// don't crash the UI. Stays in `Decimal` end-to-end so the conversion
    /// never round-trips through `Double` — `Amount.majorUnitsValue` is
    /// `Double` and would re-introduce binary-float noise. The per-currency
    /// exponent comes from `Amount.decimalPlaces(forCurrency:)` so AED/USD/JPY
    /// all scale correctly without hard-coding `100`.
    private static func majorUnits(_ money: MoneyValue?) -> Decimal {
        guard let money else { return 0 }
        let exponent = Amount.decimalPlaces(forCurrency: money.currency)
        let divisor = Decimal(Amount.pow10(exponent))
        return Decimal(money.minorAmount) / divisor
    }

    /// Resolves the visual status for a milestone.
    ///
    /// Two signals collapse to `.completed`:
    /// 1. The server's authoritative `achieved` flag (reward has been
    ///    granted), and
    /// 2. The client-observed threshold cross (`progress.isCompleted` —
    ///    `current >= target > 0`).
    ///
    /// Earlier this method trusted only the server and emitted a DEBUG
    /// warning when math disagreed. That created a brief but real UX bug:
    /// during the lag between threshold cross and server-side grant the UI
    /// rendered a fully-filled bar (`progress.ratio` clamps to `1.0`) under
    /// an `.inProgress` (orange) badge with no "Reward Achieved" label.
    /// Treating client-observed completion as completion eliminates that
    /// contradiction and matches the user-facing promise that hitting the
    /// target is the same thing as completing the milestone.
    private static func makeStatus(
        achieved: Bool,
        progress: MilestoneProgress
    ) -> MilestoneStatus {
        if achieved || progress.isCompleted { return .completed }
        return progress.current > 0 ? .inProgress : .locked
    }
}
