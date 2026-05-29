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
import SwiftUI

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
    /// Fill colour for the leading icon chip (kind-coded, per Figma).
    let iconBackgroundColor: Color
    /// Glyph tint for the leading icon (pairs with `iconBackgroundColor`).
    let iconTintColor: Color
    let kind: RewardActivityKind

    // Hashable / Equatable are synthesised across every stored field so a
    // status change (same id, different `statusPillText` / `statusPillStyle`)
    // diffs as "not equal" — id-only equality would let SwiftUI short-circuit
    // a re-render and leave the pill stale.
}

// MARK: - Mapper

/// Projects `RewardActivity` domain entities into render-ready row models.
struct RewardActivityViewItemMapper {

    private let dateFormatter = DisplayDateFormatter()

    /// Projects a `RewardActivity` domain entity into a render-ready row model.
    func make(from domain: RewardActivity) -> RewardActivityViewItem {
        RewardActivityViewItem(
            id: domain.id,
            displayTitle: title(for: domain),
            displayDate: dateFormatter.string(from: domain.occurredAt),
            amountValue: domain.amount.majorUnitsValue,
            statusPillStyle: pillStyle(for: domain.status),
            statusPillText: pillText(for: domain.status),
            iconSystemName: iconSystemName(for: domain.kind),
            iconBackgroundColor: iconBackgroundColor(for: domain.kind),
            iconTintColor: iconTintColor(for: domain.kind),
            kind: domain.kind
        )
    }

    // MARK: - Mapping

    private func title(for activity: RewardActivity) -> String {
        switch activity.kind {
        case .earned:
            return NSLocalizedString("rewards.activity.rewardsEarned", comment: "")
        case .refunded:
            return NSLocalizedString("rewards.activity.rewardsRefunded", comment: "")
        case .spent:
            return NSLocalizedString("rewards.activity.rewardsSpent", comment: "")
        case .investmentApplied:
            return activity.title
        }
    }

    private func iconSystemName(for kind: RewardActivityKind) -> String {
        switch kind {
        case .earned, .refunded: return "arrow.down.left"
        case .spent: return "arrow.up.right"
        case .investmentApplied: return "chart.line.uptrend.xyaxis"
        }
    }

    /// Icon-chip fill, kind-coded per Figma: earned/refunded use the success
    /// well, investments the information well, spent the error well.
    private func iconBackgroundColor(for kind: RewardActivityKind) -> Color {
        switch kind {
        case .earned, .refunded: return Color.successLighter
        case .investmentApplied: return Color.alertInformationBackground
        case .spent: return Color.stateErrorLightest
        }
    }

    private func iconTintColor(for kind: RewardActivityKind) -> Color {
        switch kind {
        case .earned, .refunded: return Color.successDark
        case .investmentApplied: return Color.stateInformationBase
        case .spent: return Color.stateErrorBase
        }
    }

    private func pillStyle(for status: RewardActivityStatus) -> StatusPill.Style {
        switch status {
        case .pending: return .warning
        case .completed: return .success
        case .refunded: return .neutral
        case .funded: return .neutral
        }
    }

    private func pillText(for status: RewardActivityStatus) -> String {
        switch status {
        case .pending: return NSLocalizedString("rewards.activity.status.pending", comment: "")
        case .completed: return NSLocalizedString("rewards.activity.status.completed", comment: "")
        case .refunded: return NSLocalizedString("rewards.activity.status.refunded", comment: "")
        case .funded: return NSLocalizedString("rewards.activity.status.funded", comment: "")
        }
    }
}
