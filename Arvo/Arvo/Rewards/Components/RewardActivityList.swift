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
                RewardActivityRow(item: item)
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
        HStack(alignment: .top, spacing: 12) {
            iconChip
            VStack(alignment: .leading, spacing: 6) {
                Text(item.displayTitle)
                    .font(.blinkerSemiBold(size: 15))
                    .foregroundColor(Color.textVeryDarkGray)
                    .lineLimit(2)
                Text(item.displayDate)
                    .font(.blinker(size: 12))
                    .foregroundColor(Color.textDarkBrownGray)
                StatusPill(text: item.statusPillText, style: item.statusPillStyle)
            }
            Spacer(minLength: 8)
            CurrencyText.semiBold(
                value: item.amountValue,
                size: 16,
                color: Color.textVeryDarkGray
            )
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .rewardsCard(cornerRadius: 12)
    }

    // MARK: - Private

    private var iconChip: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.cardBackgroundLight)
                .frame(width: 36, height: 36)
            Image(systemName: item.iconSystemName)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Color.textVeryDarkGray)
        }
    }
}
