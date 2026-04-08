//
//  FinancialBreakdownCard.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 29.03.2026.
//

import SwiftUI

// MARK: - FinancialBreakdownCard

/// A card displaying a financial breakdown with an optional header, data rows, and an optional summary total.
///
/// Each data row shows a label with an optional info button and a currency value with dirham icon.
/// The summary row uses bolder typography to distinguish the total.
///
/// Supports two header styles:
/// - **Standard** (default): 42pt illustration icon, 18pt title — used in Financials tab
/// - **Compact**: 20pt system icon, 16pt title — used in Property Funding drawer
public struct FinancialBreakdownCard: View {

    // MARK: - Header Style

    public enum HeaderStyle {
        case standard
        case compact
    }

    // MARK: - Properties

    private let headerIcon: Image?
    private let title: String?
    private let subtitle: String?
    private let headerStyle: HeaderStyle
    private let rows: [FinancialRowItem]
    private let summaryLabel: String?
    private let summaryValue: String?
    private let summaryBackgroundColor: Color

    // MARK: - Initialization

    public init(
        headerIcon: Image,
        title: String,
        subtitle: String,
        headerStyle: HeaderStyle = .standard,
        rows: [FinancialRowItem],
        summaryLabel: String? = nil,
        summaryValue: String? = nil,
        summaryBackgroundColor: Color = .white
    ) {
        self.headerIcon = headerIcon
        self.title = title
        self.subtitle = subtitle
        self.headerStyle = headerStyle
        self.rows = rows
        self.summaryLabel = summaryLabel
        self.summaryValue = summaryValue
        self.summaryBackgroundColor = summaryBackgroundColor
    }

    /// Convenience initializer for cards without a header (rows only).
    public init(
        rows: [FinancialRowItem],
        summaryLabel: String? = nil,
        summaryValue: String? = nil,
        summaryBackgroundColor: Color = .white
    ) {
        self.headerIcon = nil
        self.title = nil
        self.subtitle = nil
        self.headerStyle = .standard
        self.rows = rows
        self.summaryLabel = summaryLabel
        self.summaryValue = summaryValue
        self.summaryBackgroundColor = summaryBackgroundColor
    }

    // MARK: - Body

    public var body: some View {
        VStack(spacing: 0) {
            if title != nil {
                headerSection
            }
            ForEach(rows) { row in
                dataRow(for: row)
            }
            if let summaryLabel, let summaryValue {
                summaryRow(label: summaryLabel, value: summaryValue)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.cardOutlineBright, lineWidth: 1)
        )
    }

    // MARK: - Header

    private var headerSection: some View {
        let iconSize: CGFloat = headerStyle == .compact ? 20 : 42
        let titleSize: CGFloat = headerStyle == .compact ? 16 : 18
        let spacing: CGFloat = headerStyle == .compact ? 8 : 12

        return HStack(spacing: spacing) {
            if let headerIcon {
                headerIcon
                    .resizable()
                    .scaledToFit()
                    .frame(width: iconSize, height: iconSize)
                    .foregroundStyle(Color.textDarkBrownGray)
            }

            VStack(alignment: .leading, spacing: 0) {
                if let title {
                    Text(title)
                        .font(.blinkerSemiBold(size: titleSize))
                        .foregroundStyle(Color.textVeryDarkGray)
                }
                if let subtitle {
                    Text(subtitle)
                        .font(.blinker(size: 12))
                        .foregroundStyle(Color.textDarkBrownGray)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.cardBackgroundLight)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.cardOutlineBright)
                .frame(height: 1)
        }
    }

    // MARK: - Data Row

    private func dataRow(for item: FinancialRowItem) -> some View {
        HStack(spacing: 0) {
            HStack(spacing: 4) {
                Text(item.label)
                    .font(.blinker(size: 14))
                    .foregroundStyle(Color.textDarkBrownGray)

                if item.onInfoTapped != nil {
                    Button(action: { item.onInfoTapped?() }) {
                        Image(systemName: "info.circle")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.outline1)
                    }
                    .buttonStyle(.plain)
                }
            }

            Spacer()

            HStack(spacing: 0) {
                Image.dirhamSign
                    .resizable()
                    .scaledToFit()
                    .frame(width: 14, height: 14)
                Text(item.value)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.textDarkBrownGray)
            }
        }
        .padding(12)
        .background(Color.white)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.cardOutlineBright)
                .frame(height: 1)
        }
    }

    // MARK: - Summary Row

    private func summaryRow(label: String, value: String) -> some View {
        HStack(spacing: 0) {
            Text(label)
                .font(.blinkerSemiBold(size: 14))
                .foregroundStyle(Color.textVeryDarkGray)

            Spacer()

            HStack(spacing: 0) {
                Image.dirhamSign
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                Text(value)
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundStyle(Color.textVeryDarkGray)
            }
        }
        .padding(12)
        .background(summaryBackgroundColor)
    }
}

// MARK: - Preview

#Preview("Financial Breakdown Card") {
    ScrollView {
        VStack(spacing: 24) {
            FinancialBreakdownCard(
                headerIcon: .coins,
                title: "Property Cost",
                subtitle: "Estimate for the first year of ownership",
                rows: [
                    FinancialRowItem(
                        label: "Property Price",
                        value: "997,000",
                        onInfoTapped: { }
                    ),
                    FinancialRowItem(
                        label: "Transaction Costs",
                        value: "124,844",
                        onInfoTapped: { }
                    ),
                ],
                summaryLabel: "Investment Cost",
                summaryValue: "1,121,844"
            )

            FinancialBreakdownCard(
                headerIcon: Image(systemName: "building.columns"),
                title: "Government & Regulatory Fees",
                subtitle: "Fees for property transfer and compliance",
                headerStyle: .compact,
                rows: [
                    FinancialRowItem(label: "DLD fees", value: "51,660", onInfoTapped: { }),
                    FinancialRowItem(label: "DLD trustee fee", value: "6,000", onInfoTapped: { }),
                ]
            )

            FinancialBreakdownCard(
                rows: [
                    FinancialRowItem(label: "Arvo 1.5% fee", value: "5,821", onInfoTapped: { }),
                    FinancialRowItem(label: "VAT", value: "50", onInfoTapped: { }),
                ],
                summaryLabel: "Total transaction costs",
                summaryValue: "185,965",
                summaryBackgroundColor: .secondaryGreen5
            )
        }
        .padding(16)
    }
    .background(Color.uiBackground)
}
