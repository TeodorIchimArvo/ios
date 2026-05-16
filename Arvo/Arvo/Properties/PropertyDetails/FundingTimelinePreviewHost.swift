//
//  FundingTimelinePreviewHost.swift
//  Arvo
//
//  Created by Farid Shabonov on 11.05.2026.
//
//  DEBUG-only host used by the figma-parity loop to render the Funding
//  Timeline section in isolation on a simulator so it can be screenshot
//  and diffed against the Figma export.
//
//  Activated when the app is launched with the
//  `-FundingTimelinePreview YES` argument.
//

#if DEBUG

import DesignSystem
import SwiftUI

struct FundingTimelinePreviewHost: View {
    var body: some View {
        ScrollView {
            HStack(spacing: 0) {
                VStack(spacing: 0) {
                    PropertyDetailFundingTimelineSection(
                        events: previewEvents
                    )
                    .padding(16)
                }
                .frame(width: 375, alignment: .leading)

                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color.uiBackground.ignoresSafeArea())
    }

    private var previewEvents: [PropertyDetailFundingTimelineSection.Event] {
        [
            PropertyDetailFundingTimelineSection.Event(
                title: "Establishing an SPV",
                date: Calendar.current.date(
                    from: DateComponents(year: 2025, month: 5, day: 6))!,
                status: .upcoming,
                dateLabel: "3 Weeks after Funding",
                info: InfoDrawerContent(
                    title: "Establishing an SPV",
                    body: "A Special Purpose Vehicle (SPV) is a dedicated legal entity created to hold the title deed for this property. Each property has its own SPV, ensuring your investment is ring-fenced from other assets."
                )
            ),
            PropertyDetailFundingTimelineSection.Event(
                title: "Title Deed Transfer and Share Issuance",
                date: Calendar.current.date(
                    from: DateComponents(year: 2025, month: 5, day: 13))!,
                status: .upcoming,
                dateLabel: "4 Weeks after Funding",
                info: InfoDrawerContent(
                    title: "Title Deed Transfer and Share Issuance",
                    body: "Once the funding target is reached, the property's title deed is transferred to the SPV through the Dubai Land Department. Shares in the SPV are then issued to investors in proportion to their investment."
                )
            ),
            PropertyDetailFundingTimelineSection.Event(
                title: "First Rental Payment",
                date: Calendar.current.date(
                    from: DateComponents(year: 2025, month: 5, day: 20))!,
                status: .upcoming,
                dateLabel: "5 Weeks after Funding",
                info: InfoDrawerContent(
                    title: "First Rental Payment",
                    body: "The property is tenanted and rental income begins flowing to the SPV. Net rental income is distributed to investors after deducting running costs such as service charges, administration and property management costs."
                )
            ),
        ]
    }
}

extension FundingTimelinePreviewHost {
    static var isActive: Bool {
        ProcessInfo.processInfo.arguments.contains("-FundingTimelinePreview")
    }
}

#Preview {
    FundingTimelinePreviewHost()
}

#endif
