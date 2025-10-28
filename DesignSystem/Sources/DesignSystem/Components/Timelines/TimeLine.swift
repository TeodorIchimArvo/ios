//
//  TimeLine.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 08.09.2025.
//

import SwiftUI

// MARK: - Timeline Status Enum
public enum TimelineStatus {
    case done
    case inProgress
    case upcoming
}

// MARK: - Timeline Item Model
public struct TimelineItem {
    public let title: String
    public let date: Date
    public let status: TimelineStatus
    public let ordinalSuffixProvider: ((Int) -> String)?
    
    public init(
        title: String, 
        date: Date, 
        status: TimelineStatus,
        ordinalSuffixProvider: ((Int) -> String)? = nil
    ) {
        self.title = title
        self.date = date
        self.status = status
        self.ordinalSuffixProvider = ordinalSuffixProvider
    }
}

// MARK: - Timeline Component
public struct TimeLine: View {
    private let items: [TimelineItem]

    public init(items: [TimelineItem]) {
        self.items = items
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                TimelineItemView(
                    item: item,
                    isLast: index == items.count - 1,
                    nextItem: index < items.count - 1 ? items[index + 1] : nil
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Timeline Item View
private struct TimelineItemView: View {
    let item: TimelineItem
    let isLast: Bool
    let nextItem: TimelineItem?

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d"
        return formatter
    }()

    private let yearFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy"
        return formatter
    }()

    private func formatDate(_ date: Date) -> String {
        let day = Calendar.current.component(.day, from: date)
        let ordinalSuffix = item.ordinalSuffixProvider?(day) ?? ""
        let monthDayPart = dateFormatter.string(from: date)
        let year = yearFormatter.string(from: date)
        return "\(monthDayPart)\(ordinalSuffix) \(year)"
    }
    
    private func formatDateWithSuperscript(_ date: Date) -> AttributedString {
        let day = Calendar.current.component(.day, from: date)
        let ordinalSuffix = item.ordinalSuffixProvider?(day) ?? ""
        let monthDayPart = dateFormatter.string(from: date)
        let year = yearFormatter.string(from: date)
        
        var attributedString = AttributedString("\(monthDayPart)\(ordinalSuffix) \(year)")
        
        // Find the ordinal suffix and make it superscript
        if !ordinalSuffix.isEmpty, let range = attributedString.range(of: ordinalSuffix) {
            attributedString[range].font = .system(size: 10, weight: .regular)
            attributedString[range].baselineOffset = 4
        }
        
        return attributedString
    }

    
    private var shouldShowLine: Bool {
        nextItem != nil
    }
    
    private var isDashedLine: Bool {
        guard let nextItem else { return false }
        return nextItem.status == .upcoming
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Timeline indicator and line
            VStack(spacing: 0) {
                timelineIndicator

                if !isLast && shouldShowLine {
                    if isDashedLine {
                        DashedLineView()
                            .frame(width: 4)
                            .frame(maxHeight: .infinity)
                    } else {
                        Rectangle()
                            .fill(Color(.filterLightGray))
                            .frame(width: 4)
                            .frame(maxHeight: .infinity)
                    }
                }
            }

            // Content
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    if item.status == .inProgress {
                        Text(item.title)
                            .font(.blinkerSemiBold(size: 14))
                            .foregroundStyle(Color(.timelineDateGray))
                        + Text(" In Progress")
                            .font(.blinker(size: 12))
                            .foregroundStyle(Color(.secondaryGreen2))
                    } else {
                        Text(item.title)
                            .font(.blinkerSemiBold(size: 14))
                            .foregroundStyle(Color(.timelineDateGray))
                    }

                    Spacer()

                    if item.status == .done {
                        Text(formatDateWithSuperscript(item.date))
                            .font(.blinkerSemiBold(size: 12))
                            .foregroundStyle(.gray)
                    } else if item.status == .inProgress {
                        Text(formatDateWithSuperscript(item.date))
                            .font(.blinkerSemiBold(size: 12))
                            .foregroundStyle(.gray)
                    } else if item.status == .upcoming {
                        Text("Est. \(formatDateWithSuperscript(item.date))")
                            .font(.blinkerSemiBold(size: 12))
                            .foregroundStyle(.gray)
                    }
                }
            }
            .padding(.bottom, isLast ? 0 : 20)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var timelineIndicator: some View {
        ZStack {
            // Bordered circle background
            Circle()
                .fill(Color(.filterLightGray).opacity(0.3))
                .frame(width: 24, height: 24)
                .overlay(
                    Circle()
                        .stroke(Color(.filterLightGray), lineWidth: 1)
                )

            // Content inside the circle
            switch item.status {
            case .done:
                Image("timeLine_checkmark", bundle: .module)
                    .resizable()
                    .frame(width: 14, height: 14)

            case .inProgress:
                Circle()
                    .fill(Color(.secondaryGreen2))
                    .frame(width: 8, height: 8)

            case .upcoming:
                Circle()	
                    .fill(Color(.secondaryRed4))
                    .frame(width: 8, height: 8)
            }
        }
    }
}

// MARK: - Dashed Line View
private struct DashedLineView: View {
    var body: some View {
        GeometryReader { geometry in
            let height = geometry.size.height
            let dashHeight: CGFloat = 8
            let dashWidth: CGFloat = 4
            let idealGap: CGFloat = 3
            
            // Calculate how many dashes fit with ideal spacing
            let dashWithGap = dashHeight + idealGap
            let numberOfDashes = max(1, Int((height + idealGap) / dashWithGap))
            
            // Calculate actual gap to evenly distribute dashes
            let totalDashHeight = CGFloat(numberOfDashes) * dashHeight
            let totalGapHeight = height - totalDashHeight
            let actualGap = numberOfDashes > 1 ? totalGapHeight / CGFloat(numberOfDashes - 1) : 0
            
            VStack(spacing: actualGap) {
                ForEach(0..<numberOfDashes, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(.filterLightGray))
                        .frame(width: dashWidth, height: dashHeight)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// MARK: - Preview
#Preview {
    // English ordinal suffix provider
    let englishOrdinalSuffix: (Int) -> String = { day in
        switch day {
        case 11, 12, 13:
            return "th"
        default:
            switch day % 10 {
            case 1:
                return "st"
            case 2:
                return "nd"
            case 3:
                return "rd"
            default:
                return "th"
            }
        }
    }
    
    // Arabic ordinal suffix provider (no ordinal suffixes in Arabic)
    let arabicOrdinalSuffix: (Int) -> String = { _ in
        return ""
    }
    
    return VStack(spacing: 20) {
        // English timeline with ordinal suffixes
        TimeLine(items: [
            TimelineItem(
                title: "Establishing an SPV",
                date: Calendar.current.date(from: DateComponents(year: 2025, month: 4, day: 15))!,
                status: .done,
                ordinalSuffixProvider: englishOrdinalSuffix
            ),
            TimelineItem(
                title: "Fund Transfer",
                date: Calendar.current.date(from: DateComponents(year: 2025, month: 4, day: 15))!,
                status: .done,
                ordinalSuffixProvider: englishOrdinalSuffix
            ),
            TimelineItem(
                title: "Title Deed Transfer and Share Issuance",
                date: Calendar.current.date(from: DateComponents(year: 2025, month: 4, day: 15))!,
                status: .inProgress,
                ordinalSuffixProvider: englishOrdinalSuffix
            ),
            TimelineItem(
                title: "First Rental Payment",
                date: Calendar.current.date(from: DateComponents(year: 2025, month: 6, day: 30))!,
                status: .upcoming,
                ordinalSuffixProvider: englishOrdinalSuffix
            ),
            TimelineItem(
                title: "Second Rental Payment",
                date: Calendar.current.date(from: DateComponents(year: 2025, month: 9, day: 30))!,
                status: .upcoming,
                ordinalSuffixProvider: englishOrdinalSuffix
            ),
        ])
        .padding(20)
        .frame(maxHeight: 400)
        
        // Arabic timeline without ordinal suffixes
        TimeLine(items: [
            TimelineItem(
                title: "إنشاء SPV",
                date: Calendar.current.date(from: DateComponents(year: 2025, month: 4, day: 15))!,
                status: .done,
                ordinalSuffixProvider: arabicOrdinalSuffix
            ),
            TimelineItem(
                title: "تحويل الأموال",
                date: Calendar.current.date(from: DateComponents(year: 2025, month: 4, day: 15))!,
                status: .done,
                ordinalSuffixProvider: arabicOrdinalSuffix
            ),
            TimelineItem(
                title: "نقل سند الملكية وإصدار الأسهم",
                date: Calendar.current.date(from: DateComponents(year: 2025, month: 4, day: 15))!,
                status: .inProgress,
                ordinalSuffixProvider: arabicOrdinalSuffix
            ),
        ])
        .padding(20)
        .frame(maxHeight: 200)
    }
}
