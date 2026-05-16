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

// MARK: - Timeline Indicator Style
public enum TimelineIndicatorStyle {
    /// Filled checkmark for `.done`, filled-ring dot otherwise.
    case checkmark
    /// Outlined ring with inner ring for all statuses (Funding Timeline design).
    case ring
}

// MARK: - Timeline Item Model
public struct TimelineItem {
    public let title: String
    public let date: Date
    public let status: TimelineStatus
    public let ordinalSuffixProvider: ((Int) -> String)?
    /// When non-nil, overrides the formatted date with a relative string
    /// (e.g. "3 Weeks after Funding").
    public let dateLabel: String?
    /// When non-nil, an info icon trailing the title triggers this closure.
    public let onInfoTapped: (() -> Void)?

    public init(
        title: String,
        date: Date,
        status: TimelineStatus,
        ordinalSuffixProvider: ((Int) -> String)? = nil,
        dateLabel: String? = nil,
        onInfoTapped: (() -> Void)? = nil
    ) {
        self.title = title
        self.date = date
        self.status = status
        self.ordinalSuffixProvider = ordinalSuffixProvider
        self.dateLabel = dateLabel
        self.onInfoTapped = onInfoTapped
    }
}

// MARK: - Timeline Component
public struct TimeLine: View {
    private let items: [TimelineItem]
    private let indicatorStyle: TimelineIndicatorStyle
    private let rowSpacing: CGFloat
    private let columnSpacing: CGFloat

    public init(
        items: [TimelineItem],
        indicatorStyle: TimelineIndicatorStyle = .checkmark,
        rowSpacing: CGFloat = 8,
        columnSpacing: CGFloat = 16
    ) {
        self.items = items
        self.indicatorStyle = indicatorStyle
        self.rowSpacing = rowSpacing
        self.columnSpacing = columnSpacing
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                TimelineItemView(
                    item: item,
                    isLast: index == items.count - 1,
                    nextItem: index < items.count - 1 ? items[index + 1] : nil,
                    indicatorStyle: indicatorStyle,
                    rowSpacing: rowSpacing,
                    columnSpacing: columnSpacing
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
    let indicatorStyle: TimelineIndicatorStyle
    let rowSpacing: CGFloat
    let columnSpacing: CGFloat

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

        if !ordinalSuffix.isEmpty, let range = attributedString.range(of: ordinalSuffix) {
            attributedString[range].font = .system(size: 10, weight: .regular)
            attributedString[range].baselineOffset = 4
        }

        return attributedString
    }

    private var isDashedLine: Bool {
        if indicatorStyle == .ring { return true }
        return item.status == .inProgress || item.status == .upcoming
    }

    var body: some View {
        HStack(alignment: .top, spacing: columnSpacing) {
            // Timeline indicator and line
            VStack(spacing: 0) {
                timelineIndicator

                if !isLast {
                    timelineConnectingLine
                }
            }
            .frame(width: 16)

            // Content
            HStack(alignment: .top, spacing: 2) {
                titleAndStatus

                Spacer(minLength: 4)

                Text(rightHandSideText)
                    .font(.blinkerSemiBold(size: 12))
                    .foregroundStyle(Color.outline1)
                    .layoutPriority(1)
            }
            .padding(.bottom, isLast ? 0 : rowSpacing)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var titleAndStatus: some View {
        VStack(alignment: .leading, spacing: 0) {
            titleText
                .fixedSize(horizontal: false, vertical: true)

            if item.status == .inProgress {
                Text("In Progress")
                    .font(.blinker(size: 12))
                    .foregroundStyle(Color.primaryGreen)
            }
        }
    }

    /// Title with optional inline info icon. Using `Text` composition keeps
    /// the icon flowing on the last line when the title wraps, which matches
    /// the Figma "Funding Timeline" layout for the 2-line title case. When an
    /// `onInfoTapped` handler is supplied the whole title region becomes a
    /// tap target — there's no way to make a `Text(Image:)` inside a
    /// concatenated `Text` independently tappable.
    @ViewBuilder
    private var titleText: some View {
        if let onInfoTapped = item.onInfoTapped {
            Button(action: onInfoTapped) {
                titleWithInlineIcon
            }
            .buttonStyle(.plain)
            .contentShape(Rectangle())
        } else {
            Text(item.title)
                .font(.blinkerSemiBold(size: 14))
                .foregroundStyle(Color.sand2)
                .lineSpacing(0)
        }
    }

    private var titleWithInlineIcon: Text {
        Text(item.title)
            .font(.blinkerSemiBold(size: 14))
            .foregroundColor(Color.sand2)
        + Text(" ")
        + Text(Image(systemName: "info.circle"))
            .font(.system(size: 13))
            .foregroundColor(Color.sand6)
    }

    private var rightHandSideText: AttributedString {
        if let label = item.dateLabel {
            return AttributedString(label)
        }
        return formatDateWithSuperscript(item.date)
    }

    private var timelineConnectingLine: some View {
        Group {
            if isDashedLine {
                DashedLineView()
                    .frame(width: 2)
                    .frame(maxHeight: .infinity)
            } else {
                Rectangle()
                    .fill(Color(.sand7))
                    .frame(width: 2)
                    .frame(maxHeight: .infinity)
            }
        }
    }

    @ViewBuilder
    private var timelineIndicator: some View {
        if indicatorStyle == .ring {
            ringIndicator
        } else {
            switch item.status {
            case .done:
                Image("timeLine_checkmark", bundle: .module)
                    .resizable()
                    .frame(width: 16, height: 16)

            case .inProgress:
                ZStack {
                    Circle()
                        .stroke(Color(.sand7), lineWidth: 1)
                        .frame(width: 14, height: 14)

                    Circle()
                        .fill(Color(.secondaryGreen2))
                        .frame(width: 8, height: 8)
                }
                .frame(width: 16, height: 16)

            case .upcoming:
                ZStack {
                    Circle()
                        .stroke(Color(.sand7), lineWidth: 1)
                        .frame(width: 14, height: 14)

                    Circle()
                        .fill(Color(.secondaryRed4))
                        .frame(width: 8, height: 8)
                }
                .frame(width: 16, height: 16)
            }
        }
    }

    private var ringIndicator: some View {
        ZStack {
            Circle()
                .stroke(Color(.sand7), lineWidth: 1)
                .frame(width: 13, height: 13)

            Circle()
                .fill(Color(.secondaryRed4))
                .frame(width: 6.5, height: 6.5)
        }
        .frame(width: 16, height: 16)
    }
}

// MARK: - Dashed Line View
private struct DashedLineView: View {
    var body: some View {
        GeometryReader { geometry in
            let height = geometry.size.height
            let dashHeight: CGFloat = 6
            let dashWidth: CGFloat = 2
            let idealGap: CGFloat = 3

            let dashWithGap = dashHeight + idealGap
            let numberOfDashes = max(1, Int((height + idealGap) / dashWithGap))

            let totalDashHeight = CGFloat(numberOfDashes) * dashHeight
            let totalGapHeight = height - totalDashHeight
            let actualGap = numberOfDashes > 1 ? totalGapHeight / CGFloat(numberOfDashes - 1) : 0

            VStack(spacing: actualGap) {
                ForEach(0..<numberOfDashes, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 1)
                        .fill(Color(.sand7))
                        .frame(width: dashWidth, height: dashHeight)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// MARK: - Preview
#Preview {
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

    let arabicOrdinalSuffix: (Int) -> String = { _ in
        return ""
    }

    return VStack(spacing: 20) {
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
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)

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
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
    }
    .padding(20)
}
