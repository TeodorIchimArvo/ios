//
//  RewardActivityList.swift
//  Arvo
//
//  Renders the rewards activity ledger: empty state, one row per item,
//  and a `ShowMoreButton` when more pages remain.
//

import DesignSystem
import SwiftUI
import RewardsDomain

struct RewardActivityList: View {
    let items: [RewardActivityViewItem]
    let isLoadingMore: Bool
    let hasMore: Bool
    let onLoadMore: () -> Void
    /// Called when the user taps an activity row.
    let onSelect: (RewardActivityViewItem) -> Void

    @ViewBuilder
    var body: some View {
        if items.isEmpty {
            emptyState
        }
        if !items.isEmpty {
            populatedList
        }
    }

    // MARK: - Subviews

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Image(systemName: "star")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color.statusSuccessGreenAlt)
                Text(NSLocalizedString("rewards.activity.empty.title", comment: ""))
                    .font(.blinkerSemiBold(size: 18))
                    .foregroundColor(Color.textVeryDarkGray)
            }
            Text(NSLocalizedString("rewards.activity.empty.body", comment: ""))
                .font(.blinker(size: 14))
                .foregroundColor(Color.textSoft300)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .rewardsCard(cornerRadius: 10)
    }

    private var populatedList: some View {
        LazyVStack(spacing: 10) {
            ForEach(items) { item in
                Button {
                    onSelect(item)
                } label: {
                    RewardActivityRow(item: item)
                }
                .buttonStyle(.plain)
            }

            if hasMore {
                ShowMoreButton(
                    title: NSLocalizedString("rewards.activity.showMore", comment: ""),
                    isLoading: isLoadingMore,
                    action: onLoadMore
                )
                .padding(.top, 4)
            }
        }
    }
}

// MARK: - Row

private struct RewardActivityRow: View {
    let item: RewardActivityViewItem

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 8) {
                iconChip
                Text(item.displayTitle)
                    .font(.blinkerSemiBold(size: 18))
                    .foregroundColor(Color.textVeryDarkGray)
                    .lineLimit(1)
                Spacer(minLength: 8)
                CurrencyText.semiBold(
                    value: item.amountValue,
                    size: 18,
                    color: Color.textVeryDarkGray
                )
            }
            HStack(spacing: 8) {
                Text(item.displayDate)
                    .font(.blinker(size: 14))
                    .foregroundColor(Color.textSoft300)
                Spacer(minLength: 8)
                StatusPill(text: item.statusPillText, style: item.statusPillStyle)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 2, x: 0, y: 1)
    }

    // MARK: - Private

    /// 24pt colour-coded chip (radius 4) — matches the Figma activity card.
    private var iconChip: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 4)
                .fill(item.iconBackgroundColor)
                .frame(width: 24, height: 24)
            Image(systemName: item.iconSystemName)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(item.iconTintColor)
        }
    }
}
