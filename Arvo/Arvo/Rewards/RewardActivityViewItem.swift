//
//  RewardActivityViewItem.swift
//  Arvo
//
//  View-layer projection of the `RewardActivity` domain entity. Pre-computes
//  the localised display strings and the `StatusPill.Style` so SwiftUI rows
//  can stay free of branching logic.
//

import CommonDomain
import DesignSystem
import Foundation
import RewardsDomain

/// Identifiable wrapper around a single rewards-activity row.
struct RewardActivityViewItem: Identifiable, Hashable {
    let id: String
    let displayTitle: String
    let displayDate: String
    let amountValue: Double
    let statusPillStyle: StatusPill.Style
    let statusPillText: String
    /// SF Symbol name for the row's leading icon, precomputed from the kind.
    let iconSystemName: String
    let kind: RewardActivityKind

    /// Projects a `RewardActivity` domain entity into a render-ready row model.
    static func make(from domain: RewardActivity) -> RewardActivityViewItem {
        RewardActivityViewItem(
            id: domain.id,
            displayTitle: Self.title(for: domain),
            displayDate: Self.dateFormatter.string(from: domain.occurredAt),
            amountValue: domain.amount.majorUnitsValue,
            statusPillStyle: Self.pillStyle(for: domain.status),
            statusPillText: Self.pillText(for: domain.status),
            iconSystemName: Self.iconSystemName(for: domain.kind),
            kind: domain.kind
        )
    }

    // Hashable / Equatable are synthesised across every stored field so a
    // status change (same id, different `statusPillText` / `statusPillStyle`)
    // diffs as "not equal" — id-only equality would let SwiftUI short-circuit
    // a re-render and leave the pill stale.

    // MARK: - Mapping

    private static func title(for activity: RewardActivity) -> String {
        switch activity.kind {
        case .earned:
            return NSLocalizedString("rewards.activity.rewardsEarned", comment: "")
        case .refunded:
            return NSLocalizedString("rewards.activity.rewardsRefunded", comment: "")
        case .investmentApplied:
            return activity.title
        }
    }

    private static func iconSystemName(for kind: RewardActivityKind) -> String {
        switch kind {
        case .earned: return "arrow.up.right"
        case .refunded: return "arrow.uturn.backward"
        case .investmentApplied: return "house"
        }
    }

    private static func pillStyle(for status: RewardActivityStatus) -> StatusPill.Style {
        switch status {
        case .pending: return .warning
        case .completed: return .success
        case .refunded: return .neutral
        case .funded: return .info
        }
    }

    private static func pillText(for status: RewardActivityStatus) -> String {
        switch status {
        case .pending: return NSLocalizedString("rewards.activity.status.pending", comment: "")
        case .completed: return NSLocalizedString("rewards.activity.status.completed", comment: "")
        case .refunded: return NSLocalizedString("rewards.activity.status.refunded", comment: "")
        case .funded: return NSLocalizedString("rewards.activity.status.funded", comment: "")
        }
    }

    /// English-only `MMM d, yyyy` formatter. Pinned to `en_US_POSIX` because
    /// `dateFormat` interprets the literal pattern in the formatter's locale —
    /// on a non-English device, the system locale would localise `MMM` into
    /// the user's language (e.g. `mai 25, 2026`) which doesn't match the
    /// rendered design. `timeZone` is intentionally left at the system
    /// default: the wire-format `occurredAt` is UTC, but rendering in the
    /// user's local TZ is the right user-facing behaviour.
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "MMM d, yyyy"
        return formatter
    }()
}
