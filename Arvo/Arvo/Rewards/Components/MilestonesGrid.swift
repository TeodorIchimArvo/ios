//
//  MilestonesGrid.swift
//  Arvo
//
//  One section per milestone category, each rendered as a lazy horizontal
//  carousel of milestone cards (reuses DesignSystem `SectionedHorizontalCarousel`).
//

import DesignSystem
import SwiftUI
import RewardsDomain

struct MilestonesGrid: View {
    let collection: MilestoneCollection
    private let presentation = MilestonePresentation()

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            section(
                title: NSLocalizedString("rewards.milestones.section.propertyInvestments", comment: ""),
                milestones: collection.propertyCount
            )
            section(
                title: NSLocalizedString("rewards.milestones.section.referrals", comment: ""),
                milestones: collection.referrals
            )
            section(
                title: NSLocalizedString("rewards.milestones.section.capital", comment: ""),
                milestones: collection.capitalTier
            )
        }
    }

    // MARK: - Private

    @ViewBuilder
    private func section(title: String, milestones: [Milestone]) -> some View {
        if !milestones.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text(title)
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(Color.textVeryDarkGray)

                SectionedHorizontalCarousel(
                    items: milestones,
                    cardWidth: ProgressMilestoneCard.designWidth,
                    spacing: 12,
                    peek: 0
                ) { milestone in
                    ProgressMilestoneCard(
                        model: presentation.cardModel(for: milestone)
                    )
                }
            }
        }
    }
}
