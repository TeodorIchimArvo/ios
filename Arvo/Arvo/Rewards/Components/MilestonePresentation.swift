//
//  MilestonePresentation.swift
//  Arvo
//
//  Tiny mapping helpers shared by the milestone carousel and grid. Pulled
//  out so the two views can derive the same `ProgressMilestoneCard.Model`
//  shape from a domain `Milestone` without duplicating copy.
//

import CommonDomain
import DesignSystem
import Foundation
import RewardsDomain
import SwiftUI

enum MilestonePresentation {

    static func cardModel(for milestone: Milestone) -> ProgressMilestoneCard.Model {
        ProgressMilestoneCard.Model(
            icon: badgeImage(for: milestone),
            title: localizedTitle(for: milestone),
            tierLabel: localizedTierName(for: milestone.tier),
            subline: subline(for: milestone),
            currentText: currentText(for: milestone.progress),
            rewardText: rewardText(for: milestone),
            progressRatio: milestone.progress.ratio,
            isCompleted: milestone.status == .completed
        )
    }

    /// Resolve the milestone's user-facing title from `Localizable.strings`,
    /// keyed by `(category, tier)`. Falls back to the server-provided
    /// `milestone.title` when no localised string exists for that key —
    /// `NSLocalizedString(_:value:comment:)` returns `value` only when the
    /// key is missing from every loaded bundle. This way design owns the
    /// copy without re-shipping the app, and a new server-only tier still
    /// renders something sensible.
    ///
    /// When the server's `name` is also empty we fall back to the tier's
    /// human-readable display name (e.g. "Tier 1") so the card — which has
    /// `lineLimit(1)` on the title — never renders blank.
    static func localizedTitle(for milestone: Milestone) -> String {
        let key = "rewards.milestone.title.\(categorySlug(for: milestone.category)).tier\(tierNumber(for: milestone.tier))"
        let fallback = milestone.title.isEmpty ? milestone.tier.displayName : milestone.title
        return NSLocalizedString(key, value: fallback, comment: "")
    }

    // MARK: - Mapping

    /// Returns the bundled badge artwork for a milestone — one PNG per
    /// `(category, tier)` pair, e.g. `badge-property-tier1`. The asset is
    /// shipped in the DesignSystem `Assets.xcassets/MilestoneBadges` group.
    static func badgeImage(for milestone: Milestone) -> Image {
        let slug = categorySlug(for: milestone.category)
        let tier = tierNumber(for: milestone.tier)
        return Image(designSystem: "badge-\(slug)-tier\(tier)")
    }

    /// Stable per-category slug used to build BOTH the badge asset key
    /// (`badge-<slug>-tier<N>`) AND the localized title key
    /// (`rewards.milestone.title.<slug>.tier<N>`). Adding a fourth category
    /// therefore requires synchronously updating: this switch + the
    /// `MilestoneCategory` enum + 4 badge images in `Assets.xcassets` +
    /// 4 locale keys per locale in `Localizable.strings`. Kept local rather
    /// than promoted onto `MilestoneCategory` so the domain enum doesn't
    /// inherit a presentation-layer concern.
    private static func categorySlug(for category: MilestoneCategory) -> String {
        switch category {
        case .propertyCount: return "property"
        case .referrals: return "referrals"
        case .capitalTier: return "capital"
        }
    }

    private static func tierNumber(for tier: MilestoneTier) -> Int {
        switch tier {
        case .tier1: return 1
        case .tier2: return 2
        case .tier3: return 3
        case .tier4: return 4
        }
    }

    static func localizedTierName(for tier: MilestoneTier) -> String {
        let format = NSLocalizedString("rewards.milestones.tier.format", comment: "")
        return String(format: format, tierNumber(for: tier))
    }

    static func subline(for milestone: Milestone) -> String {
        let target = decimalToInt(milestone.progress.target)
        switch milestone.category {
        case .propertyCount:
            return String(format: NSLocalizedString("rewards.milestone.subline.propertyCount", comment: ""), target)
        case .referrals:
            return String(format: NSLocalizedString("rewards.milestone.subline.referrals", comment: ""), target)
        case .capitalTier:
            return String(format: NSLocalizedString("rewards.milestone.subline.capitalTier", comment: ""), formatGrouped(target))
        }
    }

    static func currentText(for progress: MilestoneProgress) -> String {
        let current = decimalToInt(progress.current)
        let target = decimalToInt(progress.target)
        switch progress.unit {
        case .count:
            return String(format: NSLocalizedString("rewards.milestone.currentText.count", comment: ""), current, target)
        case .currency:
            return String(format: NSLocalizedString("rewards.milestone.currentText.currency", comment: ""), formatGrouped(current), formatGrouped(target))
        }
    }

    /// Two parallel format strings — `reward.format` for in-progress / locked
    /// ("150 Reward") and `reward.achieved.format` for completed
    /// ("150 Reward Achieved") — so the achieved variant is one self-contained
    /// localized phrase instead of a runtime concatenation.
    static func rewardText(for milestone: Milestone) -> String {
        let rewardString = AmountFormatter.grouped(majorUnits: milestone.rewardAmount.majorUnitsValue)
        let key = milestone.status == .completed
            ? "rewards.milestone.reward.achieved.format"
            : "rewards.milestone.reward.format"
        return String(format: NSLocalizedString(key, comment: ""), rewardString)
    }

    private static func formatGrouped(_ value: Int) -> String {
        AmountFormatter.grouped(majorUnits: Double(value))
    }

    // TODO: `NSDecimalNumber.intValue` truncates fractional components silently.
    // This is safe today because every tier target/current is an integer
    // (property counts, referral counts, AED whole-major-unit thresholds).
    // Once `AmountFormatter` gains a `Decimal`-typed overload, route through
    // it directly to preserve fractional precision rather than rounding here.
    //
    // Until then: DEBUG-assert that the value has no fractional component.
    // If the backend ever ships a fractional cash threshold (e.g. AED
    // 5,000.50) the silent truncation in #110's `MilestoneMapper.majorUnits`
    // — which deliberately stays in `Decimal` end-to-end to preserve
    // precision — would be undone here without a single line of warning.
    // The assert turns that latent bug into a loud one in dev / CI so the
    // drift is caught before it ships.
    private static func decimalToInt(_ decimal: Decimal) -> Int {
        #if DEBUG
        let rounded = NSDecimalNumber(decimal: decimal).intValue
        let reconstructed = Decimal(rounded)
        assert(
            decimal == reconstructed,
            "MilestonePresentation.decimalToInt: fractional precision lost converting \(decimal) → \(rounded). Backend likely ships a non-integer milestone value; route this site through a Decimal-aware formatter before shipping."
        )
        return rounded
        #else
        return NSDecimalNumber(decimal: decimal).intValue
        #endif
    }
}
