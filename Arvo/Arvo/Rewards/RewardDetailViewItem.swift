//
//  RewardDetailViewItem.swift
//  Arvo
//
//  View-layer projection of a `RewardActivity` for the Reward Detail bottom
//  sheet. Pre-computes all display strings and style tokens so the sheet view
//  stays free of branching logic.
//

import CommonDomain
import DesignSystem
import Foundation
import RewardsDomain

// MARK: - Note Style

/// The visual style of the footer-note box at the bottom of the detail sheet.
enum NoteStyle {
    /// Green treatment — all conditions met / reward credited.
    case success
    /// Neutral treatment — reward is pending or informational.
    case neutral
}

// MARK: - Projection

/// Identifiable render-ready model for the `RewardDetailSheet`.
/// Produced by `make(from:)` and driven by SwiftUI sheet presentation via
/// `.sheet(item:)`.
struct RewardDetailViewItem: Identifiable {

    // MARK: - Properties

    /// The backend activity id, used for SwiftUI identity.
    let id: String

    /// Sheet title driven by the activity kind.
    let title: String

    /// Major-unit amount value, ready for `CurrencyText`.
    let amountValue: Double

    /// Full transaction UUID string (uppercased).
    let transactionId: String

    /// Localised left-hand label for the balance row — "Added to" for incoming
    /// rewards, "Deducted from" for outgoing (spent) rows.
    let addedToLabel: String

    /// Localised "Rewards Balance" value for the balance row.
    let addedTo: String

    /// Optional milestone label — e.g. `"Property Investment \"First Investment\""`.
    /// Only present when the activity has milestone data.
    let milestoneText: String?

    /// Pre-formatted date string using `MMM d, yyyy` in `en_US_POSIX`.
    let dateText: String

    /// Status pill label text.
    let statusPillText: String

    /// Status pill visual style.
    let statusPillStyle: StatusPill.Style

    /// Optional investment-order identifier — present on refunded activity rows.
    let investmentId: String?

    /// Optional related-property display data — present on refunded rows.
    let relatedProperty: RelatedPropertyDisplay?

    /// Optional footer note shown beneath the detail rows.
    let footerNote: FooterNote?

    // MARK: - Nested Types

    /// Pre-formatted property summary for `PropertyThumbnailRow`.
    struct RelatedPropertyDisplay {
        let name: String
        /// Pre-formatted beds label, e.g. `"2 Bed"`.
        let bedsText: String
        /// Pre-formatted area label, e.g. `"1,002 sq. ft."`. The design uses
        /// sq. ft.; the value sourced from `sqMeters` is formatted with the
        /// thousands grouping through `AmountFormatter` and labelled sq. ft.
        /// to match the Figma spec.
        let areaText: String
    }

    /// The footer note to render at the bottom of the sheet.
    struct FooterNote {
        let text: String
        let style: NoteStyle
        /// Whether a leading icon is shown inside the note box.
        /// - `.success` always has a checkmark icon; this flag controls the
        ///   neutral-style info icon (shown for achievement-pending, hidden for
        ///   referral-pending).
        let hasLeadingIcon: Bool
        let showReadMore: Bool
    }

}

// MARK: - Mapper

/// Projects a `RewardActivity` domain entity into a render-ready sheet model.
struct RewardDetailViewItemMapper {

    private let dateFormatter = DisplayDateFormatter()

    /// Projects a `RewardActivity` domain entity into a render-ready sheet model.
    /// - Parameter domain: The domain entity to project.
    /// - Returns: A fully pre-computed `RewardDetailViewItem`.
    func make(from domain: RewardActivity) -> RewardDetailViewItem {
        RewardDetailViewItem(
            id: domain.id,
            title: title(for: domain.kind),
            amountValue: domain.amount.majorUnitsValue,
            transactionId: domain.transactionId.uuidString.uppercased(),
            addedToLabel: balanceRowLabel(for: domain.direction),
            addedTo: NSLocalizedString("rewards.detail.addedToValue", comment: ""),
            milestoneText: milestoneText(for: domain.milestone),
            dateText: dateFormatter.string(from: domain.occurredAt),
            statusPillText: pillText(for: domain.status),
            statusPillStyle: pillStyle(for: domain.status),
            investmentId: domain.investmentId?.uuidString.uppercased(),
            relatedProperty: relatedProperty(from: domain.relatedProperties.first),
            footerNote: footerNote(for: domain)
        )
    }

    // MARK: - Private Mapping

    private func title(for kind: RewardActivityKind) -> String {
        switch kind {
        case .earned:
            return NSLocalizedString("rewards.detail.title.earned", comment: "")
        case .refunded:
            return NSLocalizedString("rewards.detail.title.refunded", comment: "")
        case .spent:
            return NSLocalizedString("rewards.detail.title.spent", comment: "")
        case .investmentApplied:
            // Investment rows route to the order-detail screen, never this
            // sheet — guard against a future caller mis-projecting them.
            assertionFailure("RewardDetailViewItem is not used for .investmentApplied rows")
            return NSLocalizedString("rewards.detail.title.earned", comment: "")
        }
    }

    /// Left-hand label for the balance row. Outgoing (spent) rewards leave the
    /// balance, so "Added to" would be wrong — they read "Deducted from".
    private func balanceRowLabel(for direction: RewardActivityDirection) -> String {
        switch direction {
        case .incoming:
            return NSLocalizedString("rewards.detail.addedTo", comment: "")
        case .outgoing:
            return NSLocalizedString("rewards.detail.deductedFrom", comment: "")
        }
    }

    private func pillStyle(for status: RewardActivityStatus) -> StatusPill.Style {
        switch status {
        case .pending: return .warning
        case .completed: return .success
        case .refunded: return .neutral
        case .funded: return .info
        }
    }

    private func pillText(for status: RewardActivityStatus) -> String {
        switch status {
        case .pending:
            return NSLocalizedString("rewards.activity.status.pending", comment: "")
        case .completed:
            return NSLocalizedString("rewards.activity.status.completed", comment: "")
        case .refunded:
            return NSLocalizedString("rewards.activity.status.refunded", comment: "")
        case .funded:
            return NSLocalizedString("rewards.activity.status.funded", comment: "")
        }
    }

    private func milestoneText(for info: RewardActivityMilestoneInfo?) -> String? {
        guard let info else { return nil }
        let categoryLabel = milestoneCategoryLabel(for: info.category)
        return "\(categoryLabel) \"\(info.name)\""
    }

    private func milestoneCategoryLabel(for category: MilestoneCategory) -> String {
        switch category {
        case .propertyCount:
            return NSLocalizedString("rewards.detail.milestone.category.propertyCount", comment: "")
        case .referrals:
            return NSLocalizedString("rewards.detail.milestone.category.referrals", comment: "")
        case .capitalTier:
            return NSLocalizedString("rewards.detail.milestone.category.capitalTier", comment: "")
        }
    }

    private func relatedProperty(
        from domain: RewardActivityRelatedProperty?
    ) -> RewardDetailViewItem.RelatedPropertyDisplay? {
        guard let domain else { return nil }
        let bedsFormat = NSLocalizedString("rewards.detail.property.beds", comment: "")
        let bedsText = String(format: bedsFormat, domain.bedsCount)
        let areaText = areaText(from: domain.sqMeters)
        return RewardDetailViewItem.RelatedPropertyDisplay(name: domain.name, bedsText: bedsText, areaText: areaText)
    }

    /// Formats the area value with thousands grouping and the "sq. ft." suffix.
    /// Grouping routes through `AmountFormatter` so the comma/dot rules stay the
    /// single source of truth (the suffix, not the number, is what makes this
    /// non-monetary). The design labels this field in sq. ft.
    private func areaText(from sqMeters: Double) -> String {
        let formatted = AmountFormatter.grouped(majorUnits: sqMeters)
        let areaFormat = NSLocalizedString("rewards.detail.property.area", comment: "")
        return String(format: areaFormat, formatted)
    }

    /// Computes the optional footer note per the copy/status matrix.
    ///
    /// Matrix:
    /// - `.earned` + `.completed` → success note confirming the reward was credited.
    /// - `.earned` + `.pending` + `.referral` → neutral referral-pending note with injected amounts.
    /// - `.earned` + `.pending` + `.achievement` → neutral achievement-pending note.
    /// - All other cases → no footer note.
    private func footerNote(for domain: RewardActivity) -> RewardDetailViewItem.FooterNote? {
        guard domain.kind == .earned else { return nil }

        switch domain.status {
        case .completed:
            return RewardDetailViewItem.FooterNote(
                text: NSLocalizedString("rewards.detail.note.completed", comment: ""),
                style: .success,
                hasLeadingIcon: true,
                showReadMore: false
            )
        case .pending:
            return pendingFooterNote(reason: domain.reason)
        case .refunded, .funded:
            return nil
        }
    }

    private func pendingFooterNote(reason: RewardActivityReason?) -> RewardDetailViewItem.FooterNote? {
        switch reason {
        case .referral:
            let rewardFormatted = AmountFormatter.grouped(
                majorUnits: Double(ReferralProgramConstants.rewardAmountAed)
            )
            let minimumFormatted = AmountFormatter.grouped(
                majorUnits: Double(ReferralProgramConstants.minimumInvestmentAed)
            )
            let format = NSLocalizedString("rewards.detail.note.referralPending", comment: "")
            let text = String(format: format, rewardFormatted, minimumFormatted)
            return RewardDetailViewItem.FooterNote(text: text, style: .neutral, hasLeadingIcon: false, showReadMore: true)
        case .achievement:
            return RewardDetailViewItem.FooterNote(
                text: NSLocalizedString("rewards.detail.note.achievementPending", comment: ""),
                style: .neutral,
                hasLeadingIcon: true,
                showReadMore: false
            )
        case .manual, .none:
            return nil
        }
    }
}
