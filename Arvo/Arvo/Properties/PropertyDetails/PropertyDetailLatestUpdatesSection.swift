//
//  PropertyDetailLatestUpdatesSection.swift
//  Arvo
//

import DesignSystem
import SwiftUI

struct PropertyDetailLatestUpdatesSection: View {
    let timeline: [PropertyTimeline]

    private var timelineItems: [TimelineItem] {
        timeline
            .filter { $0.status == .completed }
            .map { item in
                let status: TimelineStatus
                switch item.status {
                case .completed: status = .done
                case .inProgress: status = .inProgress
                case .upcoming: status = .upcoming
                }
                return TimelineItem(
                    title: item.title,
                    date: item.date,
                    status: status,
                    ordinalSuffixProvider: Self.englishOrdinalSuffix
                )
            }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Latest Updates")
                .font(.blinkerSemiBold(size: 14))
                .foregroundStyle(Color.sand6)
                .padding(.vertical, 4)

            TimeLine(items: timelineItems)

            Button {
                // TODO: Navigate to live updates
            } label: {
                Text("Live updates")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundStyle(Color.sand2)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Helpers

    private static let englishOrdinalSuffix: (Int) -> String = { day in
        switch day {
        case 11, 12, 13:
            return "th"
        default:
            switch day % 10 {
            case 1: return "st"
            case 2: return "nd"
            case 3: return "rd"
            default: return "th"
            }
        }
    }
}
