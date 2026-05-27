//
//  ProgressMilestoneCard.swift
//  DesignSystem
//

import SwiftUI

/// Fixed-size milestone card used in the Rewards "Milestones" and
/// "Next Milestone" carousels. Mirrors the Figma "Milestone" component:
/// title + tier tag + subline on the left, a circular category badge on the
/// right, stacked above the progress bar and progress / reward detail row.
public struct ProgressMilestoneCard: View {

    // MARK: - Model

    /// Immutable data describing one milestone rendered by the card.
    public struct Model: Sendable {
        public let icon: Image
        public let title: String
        public let tierLabel: String
        public let subline: String
        public let currentText: String
        public let rewardText: String
        public let progressRatio: Double
        public let isCompleted: Bool

        /// Creates a milestone model.
        /// - Parameters:
        ///   - icon: The category icon shown inside the trailing circular badge.
        ///   - title: The milestone's name.
        ///   - tierLabel: Short tier text rendered in the pill next to the title.
        ///   - subline: One-line description of the milestone goal.
        ///   - currentText: Progress text shown in the footer (e.g. `"2/3 done"`).
        ///   - rewardText: Reward text shown in the footer.
        ///   - progressRatio: Completion ratio, clamped to the `0...1` range.
        ///   - isCompleted: Whether the milestone is achieved; drives the
        ///     completed (green) visual treatment.
        public init(
            icon: Image,
            title: String,
            tierLabel: String,
            subline: String,
            currentText: String,
            rewardText: String,
            progressRatio: Double,
            isCompleted: Bool
        ) {
            self.icon = icon
            self.title = title
            self.tierLabel = tierLabel
            self.subline = subline
            self.currentText = currentText
            self.rewardText = rewardText
            self.progressRatio = max(0, min(1, progressRatio))
            self.isCompleted = isCompleted
        }
    }

    // MARK: - Constants

    /// Fixed design width of the card per the Figma handoff. Carousels apply
    /// this so one card fills the content width with the next peeking.
    public static let designWidth: CGFloat = 292.6666564941406

    // MARK: - Properties

    private let model: Model
    private let onTap: (() -> Void)?

    // MARK: - Initialization

    /// Creates a progress milestone card.
    /// - Parameters:
    ///   - model: The milestone data to render.
    ///   - onTap: Tap handler. When `nil`, the card is non-interactive.
    public init(model: Model, onTap: (() -> Void)? = nil) {
        self.model = model
        self.onTap = onTap
    }

    // MARK: - Body

    @ViewBuilder
    public var body: some View {
        // Wrap in a `Button` only when `onTap` is actually wired. The
        // pre-existing always-wrap intercepted horizontal scroll inside
        // the `SectionedHorizontalCarousel` and added a no-op
        // accessibility trait. Visual output is identical either way.
        if let onTap {
            Button(action: onTap) {
                fullWidthContent
            }
            .buttonStyle(.plain)
        }
        if onTap == nil {
            fullWidthContent
        }
    }

    // MARK: - Layout

    private var fullWidthContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            fullWidthHeader
            fullWidthFundingInfo
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 112)
        .background(cardBackground)
    }

    private var fullWidthHeader: some View {
        HStack(alignment: .center, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    Text(model.title)
                        .font(.blinkerSemiBold(size: 18))
                        .foregroundStyle(Color.textVeryDarkGray)
                        .lineLimit(1)
                    tierTag
                }
                Text(model.subline)
                    .font(.blinker(size: 14))
                    .foregroundStyle(Color.textSoft300)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            categoryBadge
        }
    }

    private var fullWidthFundingInfo: some View {
        VStack(spacing: 8) {
            progressBar
            HStack(spacing: 8) {
                Text(model.currentText)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.textDarkBrownGray)
                Spacer(minLength: 8)
                rewardRow
            }
        }
    }

    // MARK: - Subviews

    private var tierTag: some View {
        Text(model.tierLabel)
            .font(.blinker(size: 12))
            .foregroundStyle(Color.textDarkBrownGray)
            .frame(width: 42, height: 24)
            .background(tierTagBackground)
            .shadow(color: Color.black.opacity(0.06), radius: 2, x: 0, y: 1)
    }

    private var tierTagBackground: some View {
        RoundedRectangle(cornerRadius: 6)
            .fill(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color.black.opacity(0.06), lineWidth: 1)
            )
    }

    private var categoryBadge: some View {
        ZStack {
            // Outer 48pt ring — white with a hairline stroke and a subtle
            // 1pt drop shadow for elevation. Mimics the Figma `Ellipse 73`.
            Circle()
                .fill(Color.white)
                .frame(width: 48, height: 48)
                .overlay(
                    Circle()
                        .stroke(Color.black.opacity(0.06), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.08), radius: 3, x: 0, y: 1)

            // Inner 44pt well — the tinted background the badge sits in.
            Circle()
                .fill(Color.uiBackground)
                .frame(width: 44, height: 44)

            // Category badge artwork (PNG). Original colors preserved — no
            // tint so the designed level-badge graphic shows through.
            model.icon
                .resizable()
                .scaledToFit()
                .frame(width: 36, height: 36)
        }
    }

    private var progressBar: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.mortar4)
                Capsule()
                    .fill(model.isCompleted ? Color.primaryGreen : Color.primaryOrange)
                    .frame(width: proxy.size.width * model.progressRatio)
            }
        }
        .frame(height: 8)
    }

    private var rewardRow: some View {
        HStack(spacing: 2) {
            Image.dirhamSign
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .frame(width: 14, height: 14)
            Text(model.rewardText)
                .font(.blinkerSemiBold(size: 14))
                .lineLimit(1)
        }
        .foregroundStyle(model.isCompleted ? Color.primaryGreen : Color.textDarkBrownGray)
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.strokeSoft100, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.03), radius: 1, x: 0, y: 1)
    }
}



// MARK: - Preview

#Preview("ProgressMilestoneCard") {
    let inProgress = ProgressMilestoneCard.Model(
        icon: Image(systemName: "building.2"),
        title: "Diversified",
        tierLabel: "Tier 1",
        subline: "Invest in 3 Properties",
        currentText: "1/3 done",
        rewardText: "50 Reward",
        progressRatio: 0.33,
        isCompleted: false
    )
    let completed = ProgressMilestoneCard.Model(
        icon: Image(systemName: "building.2"),
        title: "Diversified",
        tierLabel: "Tier 1",
        subline: "Invest in 3 Properties",
        currentText: "3/3 done",
        rewardText: "150 Reward Achieved",
        progressRatio: 1.0,
        isCompleted: true
    )

    return VStack(spacing: 20) {
        ProgressMilestoneCard(model: inProgress)
            .frame(width: ProgressMilestoneCard.designWidth)
        ProgressMilestoneCard(model: completed)
            .frame(width: ProgressMilestoneCard.designWidth)
    }
    .padding()
    .background(Color.uiBackground)
}
