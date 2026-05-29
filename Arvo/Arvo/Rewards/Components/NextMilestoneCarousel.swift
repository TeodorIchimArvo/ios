//
//  NextMilestoneCarousel.swift
//  Arvo
//
//  Horizontal snap-paged carousel showing one upcoming milestone per
//  category. Wraps `SectionedHorizontalCarousel` from DesignSystem.
//

import DesignSystem
import SwiftUI
import RewardsDomain

struct NextMilestoneCarousel: View {
    let milestones: [Milestone]
    private let presentation = MilestonePresentation()

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(NSLocalizedString("rewards.nextMilestone.title", comment: ""))
                .font(.blinkerSemiBold(size: 18))
                .foregroundColor(Color.textVeryDarkGray)
                .padding(.horizontal, 4)

            SectionedHorizontalCarousel(
                items: milestones,
                cardWidth: ProgressMilestoneCard.designWidth,
                spacing: 12,
                peek: 4
            ) { milestone in
                ProgressMilestoneCard(
                    model: presentation.cardModel(for: milestone)
                )
            }
        }
    }
}
