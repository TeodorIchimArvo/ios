//
//  InvestmentStrategyCard.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 21.02.2026.
//

import SwiftUI

// MARK: - CardHeightKey

private struct CardHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - InvestmentStrategyCard

/// A standalone card displaying a property overview and investment strategy information.
///
/// The card is composed of two sections:
/// - **Top**: A section title, a collapsible Documents accordion, rich body text
///   (bold property name + regular description), and an optional injected map view.
/// - **Bottom**: A flat underline tab bar with info rows — each row has a title,
///   description, and an optional trailing illustration.
///
/// The map area is generic so the caller can inject any SwiftUI view (e.g. a
/// MapTiler view, an `AsyncImage`, or `EmptyView` to omit the map altogether).
///
/// Usage:
/// ```swift
/// InvestmentStrategyCard(
///     title: "Property Overview",
///     propertyName: "Sobha Hartland Greens",
///     overview: "A residential complex made up of 6 mid-rise buildings…",
///     tabs: [
///         InvestmentStrategyTabContent(title: "Investment Strategy", rows: [
///             InvestmentStrategyRowItem(
///                 title: "High Yield",
///                 description: "Properties designed to maximize rental income…",
///                 illustration: Image.highYieldBricks
///             )
///         ])
///     ]
/// )
/// ```
public struct InvestmentStrategyCard<MapContent: View>: View {

    // MARK: - Properties

    private let title: String
    private let propertyName: String
    private let overview: String
    private let tabs: [InvestmentStrategyTabContent]
    private let documents: [InvestmentStrategyDocumentItem]
    private let onExpandMap: (() -> Void)?
    private let mapContent: MapContent

    @State private var selectedTab: Int = 0
    @State private var cardHeight: CGFloat = 400

    // MARK: - Initialization

    public init(
        title: String,
        propertyName: String,
        overview: String,
        tabs: [InvestmentStrategyTabContent],
        documents: [InvestmentStrategyDocumentItem] = [],
        onExpandMap: (() -> Void)? = nil,
        @ViewBuilder mapContent: () -> MapContent
    ) {
        self.title = title
        self.propertyName = propertyName
        self.overview = overview
        self.tabs = tabs
        self.documents = documents
        self.onExpandMap = onExpandMap
        self.mapContent = mapContent()
    }

    // MARK: - Body

    public var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            propertyOverviewSection
                .zIndex(1)
            tabsSection
        }
        .padding(16)
        .background(
            GeometryReader { geo in
                Color.clear
                    .preference(key: CardHeightKey.self, value: geo.size.height)
            }
        )
        .onPreferenceChange(CardHeightKey.self) { cardHeight = $0 }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.sand8, lineWidth: 1)
                )
        )
    }

    // MARK: - Property Overview Section

    private var propertyOverviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            headerContent
                .zIndex(1)
            mapArea
        }
    }

    private var headerContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 12) {
                Text(title)
                    .font(.blinkerSemiBold(size: 18))
                    .foregroundStyle(Color.textVeryDarkGray)

                if !documents.isEmpty {
                    DocumentsDropdown(
                        documents: documents,
                        maxHeight: max(300, cardHeight * 0.5)
                    )
                }
            }

            bodyText
                .zIndex(-1)
        }
    }

    private var bodyText: some View {
        (
            Text(propertyName)
                .font(.blinkerSemiBold(size: 14))
            + Text(" " + overview)
                .font(.blinker(size: 14))
        )
        .foregroundStyle(Color.coolGray70)
        .fixedSize(horizontal: false, vertical: true)
        .zIndex(-1)
    }

    @ViewBuilder
    private var mapArea: some View {
        ZStack(alignment: .topTrailing) {
            mapContent
                .frame(maxWidth: .infinity)
                .frame(height: 240)
                .clipShape(RoundedRectangle(cornerRadius: 20))

            if onExpandMap != nil {
                Button(action: { onExpandMap?() }) {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.textDarkBrownGray)
                        .frame(width: 36, height: 36)
                        .background(Color.uiBackground)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
                        )
                }
                .padding(16)
            }
        }
    }

    // MARK: - Tabs Section

    private var tabsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            tabBar
            infoRows
        }
    }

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

    @ViewBuilder
    private var infoRows: some View {
        if selectedTab < tabs.count {
            VStack(alignment: .leading, spacing: 16) {
                ForEach(tabs[selectedTab].rows) { row in
                    infoRow(for: row)
                }
            }
        }
    }

    private func infoRow(for item: InvestmentStrategyRowItem) -> some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.textDarkBrownGray)

                Text(item.description)
                    .font(.blinker(size: 12))
                    .foregroundStyle(Color.textDarkBrownGray)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if let illustration = item.illustration {
                illustration
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 72)
            }
        }
    }
}

// MARK: - EmptyView Convenience Init

extension InvestmentStrategyCard where MapContent == EmptyView {
    /// Creates an `InvestmentStrategyCard` with no map section.
    public init(
        title: String,
        propertyName: String,
        overview: String,
        tabs: [InvestmentStrategyTabContent],
        documents: [InvestmentStrategyDocumentItem] = [],
        onExpandMap: (() -> Void)? = nil
    ) {
        self.init(
            title: title,
            propertyName: propertyName,
            overview: overview,
            tabs: tabs,
            documents: documents,
            onExpandMap: onExpandMap,
            mapContent: { EmptyView() }
        )
    }
}

// MARK: - Preview

#Preview("Investment Strategy Card") {
    ScrollView {
        InvestmentStrategyCard(
            title: "Property Overview",
            propertyName: "Sobha Hartland Greens",
            overview: " is a residential complex made up of 6 residential mid-rise buildings and located along the Sobha Hartland Boulevard. The project was handed over in 2020 by Sobha Realty, a reputed real estate developer based in Dubai.",
            tabs: [
                InvestmentStrategyTabContent(
                    title: "Investment Strategy",
                    rows: [
                        InvestmentStrategyRowItem(
                            title: "High Yield",
                            description: "Properties designed to maximize rental income by offering higher-than-average Rental Returns.",
                            illustration: Image.highYieldBricks
                        ),
                        InvestmentStrategyRowItem(
                            title: "Historically high occupancy rates",
                            description: "Historically high occupancy rates indicate strong demand and consistent cash flow, making real estate investments more stable and profitable."
                        ),
                        InvestmentStrategyRowItem(
                            title: "Reputable Developer",
                            description: "Reputable developers enhance real estate value by ensuring quality construction, timely delivery, and strong buyer confidence, leading to higher property prices."
                        ),
                    ]
                ),
                InvestmentStrategyTabContent(
                    title: "Leasing Strategy",
                    rows: [
                        InvestmentStrategyRowItem(
                            title: "Long-term Leases",
                            description: "Properties secured with long-term tenants provide stable and predictable rental income over time."
                        ),
                    ]
                ),
            ]
        )
        .padding(16)
    }
    .background(Color.uiBackground)
}
