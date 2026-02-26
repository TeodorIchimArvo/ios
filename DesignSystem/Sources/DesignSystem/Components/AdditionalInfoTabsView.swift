//
//  AdditionalInfoTabsView.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 21.02.2026.
//

import SwiftUI

// MARK: - Model

public struct AdditionalInfoTabModel: Identifiable, Hashable {
    public let id = UUID()
    public let title: String
    public let selectedColor: Color
    public let headerImageName: String
    public let headerIconName: String
    public let iconColor: Color

    public init(
        title: String,
        selectedColor: Color,
        headerImageName: String,
        headerIconName: String,
        iconColor: Color
    ) {
        self.title = title
        self.selectedColor = selectedColor
        self.headerImageName = headerImageName
        self.headerIconName = headerIconName
        self.iconColor = iconColor
    }
}

// MARK: - Tab Shape

/// A folder-tab shape whose right edge drapes 30 pt beyond the frame,
/// overlapping the adjacent tab when used as a button background.
private struct DropletTabShape: Shape {
    func path(in rect: CGRect) -> Path {
        let cornerRadius: CGFloat = 8
        let drapeExtension: CGFloat = 30
        let bottomRightInset: CGFloat = 8

        var path = Path()
        path.move(to: CGPoint(x: rect.minX + cornerRadius, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - cornerRadius, y: rect.minY))
        path.addCurve(
            to: CGPoint(x: rect.maxX + drapeExtension, y: rect.maxY),
            control1: CGPoint(x: rect.maxX + 15, y: rect.minY),
            control2: CGPoint(x: rect.maxX - 8, y: rect.maxY)
        )
        path.addLine(to: CGPoint(x: rect.maxX - bottomRightInset, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + cornerRadius))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + cornerRadius, y: rect.minY),
            control: CGPoint(x: rect.minX, y: rect.minY)
        )
        return path
    }
}

// MARK: - AdditionalInfoTabsView

/// A tabbed container that displays folder-style tabs, animated header card illustrations,
/// and a bordered content panel. Selecting a tab:
/// - Brings it to the front via `zIndex` so its drape overlaps the neighbour
/// - Animates the background fill colour
/// - Brings the corresponding header card to the front
/// - Adjusts the content panel's top corner radii to match the active tab position
public struct AdditionalInfoTabsView<ContentView: View>: View {

    // MARK: - Properties

    @Binding private var selectedIndex: Int
    private let tabs: [AdditionalInfoTabModel]
    private let contentView: ContentView

    // MARK: - Initialization

    public init(
        tabs: [AdditionalInfoTabModel],
        selectedIndex: Binding<Int>,
        @ViewBuilder contentView: () -> ContentView
    ) {
        self.tabs = tabs
        self._selectedIndex = selectedIndex
        self.contentView = contentView()
    }

    // MARK: - Body

    public var body: some View {
        VStack(spacing: 0) {
            tabBar
            headerCards
            contentPanel
        }
    }

    // MARK: - Tab Bar

    private var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(Array(tabs.enumerated()), id: \.1.id) { index, tab in
                tabButton(for: tab, at: index)
                    .zIndex(tabZIndex(for: index))
            }
        }
        .padding(.top, 8)
    }

    private func tabButton(for tab: AdditionalInfoTabModel, at index: Int) -> some View {
        let isLast = index == tabs.count - 1
        return Button(action: { selectTab(at: index) }) {
            Text(tab.title)
                .font(.blinkerSemiBold(size: 14))
                .foregroundStyle(Color.textDarkBrown)
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .frame(maxWidth: isLast ? .infinity : nil, alignment: .leading)
                .frame(height: 37)
                .background(tabShapeBackground(for: tab, at: index))
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func tabShapeBackground(for tab: AdditionalInfoTabModel, at index: Int) -> some View {
        let isSelected = index == selectedIndex
        let isLast = index == tabs.count - 1
        let fillColor = isSelected ? tab.selectedColor : Color.uiBackground

        if isLast {
            UnevenRoundedRectangle(
                topLeadingRadius: 8,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: 8
            )
            .fill(fillColor)
            .overlay(
                UnevenRoundedRectangle(
                    topLeadingRadius: 8,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: 8
                )
                .stroke(Color.sand8, lineWidth: 1)
            )
            .animation(.easeInOut(duration: 0.3), value: selectedIndex)
        } else {
            DropletTabShape()
                .fill(fillColor)
                .overlay(DropletTabShape().stroke(Color.sand8, lineWidth: 1))
                .animation(.easeInOut(duration: 0.3), value: selectedIndex)
        }
    }

    // MARK: - Header Cards

    private var activeIconColor: Color {
        guard selectedIndex < tabs.count else { return .clear }
        return tabs[selectedIndex].iconColor
    }

    private var headerCards: some View {
        ZStack {
            ForEach(Array(tabs.enumerated()), id: \.1.id) { index, tab in
                ZStack {
                    Image(tab.headerImageName, bundle: Bundle.module)
                    Image(tab.headerIconName, bundle: Bundle.module)
                        .renderingMode(.template)
                        .foregroundStyle(activeIconColor)
                        .animation(.easeInOut(duration: 0.3), value: selectedIndex)
                }
                .offset(x: cardOffset(for: index))
                .scaleEffect(index == selectedIndex ? 1.0 : 0.95)
                .opacity(index == selectedIndex ? 1.0 : 0.7)
                .zIndex(index == selectedIndex ? Double(tabs.count) : Double(index))
                .animation(.easeInOut(duration: 0.3), value: selectedIndex)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 73)
        .background(Color.white)
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(Color.sand8)
                .frame(width: 1)
        }
        .overlay(alignment: .trailing) {
            Rectangle()
                .fill(Color.sand8)
                .frame(width: 1)
        }
    }

    // MARK: - Content Panel

    private var contentPanel: some View {
        contentView
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white)
            .clipShape(contentCornerShape)
            .overlay(contentBorder)
            .animation(.easeInOut(duration: 0.3), value: selectedIndex)
    }

    private var contentCornerShape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(
            topLeadingRadius: 0,
            bottomLeadingRadius: 16,
            bottomTrailingRadius: 16,
            topTrailingRadius: selectedIndex == tabs.count - 1 ? 0 : 16
        )
    }

    private var contentBorder: some View {
        contentCornerShape.stroke(Color.sand8, lineWidth: 1)
    }

    // MARK: - Private Helpers

    private func tabZIndex(for index: Int) -> Double {
        index == selectedIndex ? Double(tabs.count) : Double(index)
    }

    private func selectTab(at index: Int) {
        withAnimation(.easeInOut(duration: 0.3)) {
            selectedIndex = index
        }
    }

    private func cardOffset(for index: Int) -> CGFloat {
        -100 + CGFloat(index * 95)
    }
}

// MARK: - Preview

private struct AdditionalInfoTabsPreview: View {
    @State private var selected = 0

    let sampleTabs: [AdditionalInfoTabModel] = [
        AdditionalInfoTabModel(
            title: "Investment Strategy",
            selectedColor: .tabBlue,
            headerImageName: "infoCardChartPlus",
            headerIconName: "infoCardChartPlusIcon",
            iconColor: .infoCardIconBlue
        ),
        AdditionalInfoTabModel(
            title: "Financials",
            selectedColor: .tabYellow,
            headerImageName: "infoCardDiamond",
            headerIconName: "infoCardDiamondIcon",
            iconColor: .infoCardIconGold
        ),
        AdditionalInfoTabModel(
            title: "Next Steps",
            selectedColor: .tabGreen,
            headerImageName: "infoCardMap",
            headerIconName: "infoCardMapIcon",
            iconColor: .infoCardIconGreen
        ),
    ]

    var body: some View {
        VStack {
            AdditionalInfoTabsView(
                tabs: sampleTabs,
                selectedIndex: $selected
            ) {
                VStack(alignment: .leading, spacing: 12) {
                    switch selected {
                    case 0:
                        Text("High Yield")
                            .font(.blinkerSemiBold(size: 16))
                            .foregroundStyle(Color.textVeryDarkGray)
                        Text("Properties designed to maximize rental income by offering higher-than-average Rental Returns.")
                            .font(.blinker(size: 12))
                            .foregroundStyle(Color.textDarkBrownGray)
                        Text("Prime Location")
                            .font(.blinkerSemiBold(size: 16))
                            .foregroundStyle(Color.textVeryDarkGray)
                        Text("Sobha Hartland Greens is a residential complex made up of 6 residential mid-rise buildings and located along the Sobha Hartland Boulevard.")
                            .font(.blinker(size: 12))
                            .foregroundStyle(Color.textDarkBrownGray)
                    case 1:
                        HStack {
                            Text("Rental Yield").font(.blinker(size: 14))
                            Spacer()
                            Text("5.5%").font(.blinkerSemiBold(size: 14))
                        }
                        HStack {
                            Text("Annual Net Yield").font(.blinker(size: 14))
                            Spacer()
                            Text("4%").font(.blinkerSemiBold(size: 14))
                        }
                    case 2:
                        Text("1st Rental Payment")
                            .font(.blinkerSemiBold(size: 16))
                            .foregroundStyle(Color.textVeryDarkGray)
                        Text("60 Days after Funding Closes")
                            .font(.blinker(size: 12))
                            .foregroundStyle(Color.textDarkBrownGray)
                    default:
                        EmptyView()
                    }
                }
            }
            .padding(.vertical, 16)
            .background(Color.uiBackground)

            Spacer()
        }
    }
}

#Preview {
    ZStack {
        Color.gray.opacity(0.3).ignoresSafeArea()
        AdditionalInfoTabsPreview()
    }
}
