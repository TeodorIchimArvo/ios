//
//  FinancialsCard.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 21.02.2026.
//

import SwiftUI

// MARK: - FinancialsCard

/// A card that displays financial data in a flat underline tab layout.
///
/// Each tab contains a list of `FinancialRowItem` rows showing a labelled value
/// with an optional info-icon action. An optional footer note is shown below all rows.
///
/// Usage:
/// ```swift
/// FinancialsCard(
///     tabs: [
///         FinancialTab(title: "Property Cost", rows: [
///             FinancialRowItem(label: "Property Price", value: "AED 997,000"),
///             FinancialRowItem(label: "Transaction Costs", value: "AED 124,844"),
///             FinancialRowItem(
///                 label: "Investment Cost",
///                 value: "AED 1,121,844",
///                 valueColor: .statusSuccessGreenAlt
///             )
///         ]),
///         FinancialTab(title: "Rental Income (Year 1)", rows: [...])
///     ],
///     footerNote: "Estimate for the first year of ownership"
/// )
/// ```
public struct FinancialsCard: View {

    // MARK: - Properties

    private let title: String
    private let tabs: [FinancialTab]
    private let documents: [InvestmentStrategyDocumentItem]
    private let footerNote: String?
    @State private var selectedTab: Int = 0

    // MARK: - Initialization

    public init(
        title: String = "Financials",
        tabs: [FinancialTab],
        documents: [InvestmentStrategyDocumentItem] = [],
        footerNote: String? = nil
    ) {
        self.title = title
        self.tabs = tabs
        self.documents = documents
        self.footerNote = footerNote
    }

    // MARK: - Body

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            headerSection
                .zIndex(1)
            tabBar
            rows
            if let note = footerNote {
                footerView(note: note)
            }
        }
    }

    // MARK: - Header Section

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.blinkerSemiBold(size: 18))
                .foregroundStyle(Color.textVeryDarkGray)

            if !documents.isEmpty {
                DocumentsDropdown(documents: documents)
            }
        }
    }

    // MARK: - Tab Bar

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(Array(tabs.enumerated()), id: \.1.id) { index, tab in
                tabButton(title: tab.title, index: index)
            }
        }
    }

    private func tabButton(title: String, index: Int) -> some View {
        let isSelected = selectedTab == index
        return Button(action: {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTab = index
            }
        }) {
            VStack(spacing: 0) {
                Text(title)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(isSelected ? Color.textVeryDarkGray : Color.sand5)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                Rectangle()
                    .fill(isSelected ? Color.primaryOrange : Color.outline1.opacity(0.4))
                    .frame(height: 2)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Rows

    private var rows: some View {
        VStack(spacing: 12) {
            ForEach(tabs.indices, id: \.self) { index in
                if index == selectedTab {
                    ForEach(tabs[index].rows) { row in
                        rowView(for: row)
                    }
                }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: selectedTab)
    }

    private func rowView(for item: FinancialRowItem) -> some View {
        HStack(alignment: .center, spacing: 0) {
            HStack(spacing: 6) {
                Text(item.label)
                    .font(.blinker(size: 14))
                    .foregroundStyle(Color.textVeryDarkGray)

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

            Text(item.value)
                .font(.blinkerSemiBold(size: 18))
                .foregroundStyle(item.valueColor)
        }
    }

    // MARK: - Footer

    private func footerView(note: String) -> some View {
        HStack(spacing: 4) {
            Text(note)
                .font(.blinker(size: 12))
                .foregroundStyle(Color.outline1)
                .multilineTextAlignment(.center)

            Image(systemName: "questionmark.circle")
                .font(.system(size: 12))
                .foregroundStyle(Color.outline1)
        }
    }
}

// MARK: - Preview

#Preview("Financials Card") {
    ScrollView {
        FinancialsCard(
            tabs: [
                FinancialTab(
                    title: "Property Cost",
                    rows: [
                        FinancialRowItem(
                            label: "Property Price",
                            value: "AED 997,000",
                            onInfoTapped: { print("info tapped") }
                        ),
                        FinancialRowItem(
                            label: "Transaction Costs",
                            value: "AED 124,844",
                            onInfoTapped: { print("info tapped") }
                        ),
                        FinancialRowItem(
                            label: "Investment Cost",
                            value: "AED 1,121,844",
                            valueColor: .statusSuccessGreenAlt,
                            onInfoTapped: { print("info tapped") }
                        )
                    ]
                ),
                FinancialTab(
                    title: "Rental Income (Year 1)",
                    rows: [
                        FinancialRowItem(
                            label: "Gross Rental Income",
                            value: "AED 55,000",
                            onInfoTapped: { print("info tapped") }
                        ),
                        FinancialRowItem(
                            label: "Annual Costs",
                            value: "AED 16,835",
                            onInfoTapped: { print("info tapped") }
                        ),
                        FinancialRowItem(
                            label: "Net Rental Income",
                            value: "AED 38,165",
                            valueColor: .statusSuccessGreenAlt,
                            onInfoTapped: { print("info tapped") }
                        )
                    ]
                )
            ],
            footerNote: "Estimate for the first year of ownership"
        )
        .padding(16)
    }
    .background(Color.uiBackground)
}
