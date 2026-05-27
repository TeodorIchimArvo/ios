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
                    model: MilestonePresentation.cardModel(for: milestone)
                )
            }
        }
    }
}
