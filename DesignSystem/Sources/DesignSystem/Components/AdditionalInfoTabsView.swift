import SwiftUI

public struct AdditionalInfoTabModel: Identifiable, Hashable {
    public let id = UUID()
    public let title: String
    public let selectedColor: Color
    public let headerImageName: String
    
    public init(title: String, selectedColor: Color, headerImageName: String) {
        self.title = title
        self.selectedColor = selectedColor
        self.headerImageName = headerImageName
    }
}

private struct DropletTabShape: Shape {
    func path(in rect: CGRect) -> Path {
        let r: CGFloat = 18
        let bottomRightRound: CGFloat = 8
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + r, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - r, y: rect.minY))
        path.addCurve(
            to: CGPoint(x: rect.maxX + 30, y: rect.maxY),
            control1: CGPoint(x: rect.maxX + 15, y: rect.minY),
            control2: CGPoint(x: rect.maxX-8, y: rect.maxY )
        )
        path.addLine(to: CGPoint(x: rect.maxX - bottomRightRound, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + r))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + r, y: rect.minY),
            control: CGPoint(x: rect.minX, y: rect.minY)
        )

        return path
    }
}

public struct AdditionalInfoTabsView<ContentView: View>: View {
    @Binding private var selectedIndex: Int
    private let tabs: [AdditionalInfoTabModel]
    let contentView: ContentView
    
    private var selectedTab: AdditionalInfoTabModel {
        tabs[selectedIndex]
    }

    public init(tabs: [AdditionalInfoTabModel], selectedIndex: Binding<Int>, @ViewBuilder contentView: () -> ContentView) {
        self.tabs = tabs
        self._selectedIndex = selectedIndex
        self.contentView = contentView()
    }

    public var body: some View {
        VStack(spacing: 0) {
            ZStack {
                ForEach(Array(tabs.enumerated()), id: \.1.id) { index, tab in
                    tabs(visibleIndex: matchIndex(index: index))
                }
            }
            ZStack {
                ForEach(Array(tabs.enumerated()), id: \.1.id) { index, tab in
                    Image(tab.headerImageName, bundle: Bundle.module)
                        .offset(x: -100 + CGFloat(index * 95))
                }
            }
            .frame(height: 73)
            contentView
        }
//        .padding(.horizontal, 16)
    }
    
    private func matchIndex(index: Int) -> Int {
        return tabs.count - 1 - index
    }
    
    func tabs(visibleIndex: Int) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(tabs.enumerated()), id: \.1.id) { index, tab in
                Button(action: { selectedIndex = index }) {
                    Text(tab.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.black)
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 12)
                }
                .buttonStyle(.plain)
                .background(
                    VStack {
                         if index == tabs.count - 1 {
                             UnevenRoundedRectangle(topLeadingRadius: 18, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 18)
                                 .fill(index == selectedIndex ? tab.selectedColor : Color(.uiBackground))
                                 .overlay(
                                    UnevenRoundedRectangle(topLeadingRadius: 18, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 18)
                                        .stroke(Color(.sand8), lineWidth: 1)
                                 )
                         }
                         else {
                             DropletTabShape()
                                 .fill(index == selectedIndex ? tab.selectedColor : Color(.uiBackground))
                                 .overlay(
                                     DropletTabShape()
                                        .stroke(Color(.sand8), lineWidth: 1)
                                 )
                         }
                    }
                )
                .opacity(visibleIndex == index ? 1 : 0)
                .frame(height: 36)
            }
        }
        .padding(8)
    }
    
    
}

struct AdditionalInfoTabsPreview: View {
    @State private var selected = 0
    let sampleTabs: [AdditionalInfoTabModel] = [
        AdditionalInfoTabModel(
            title: "Investment Strategy", 
            selectedColor: Color(hex: "#C1DEE9"),
            headerImageName: "infoCardChartPlus"
        ),
        AdditionalInfoTabModel(
            title: "Financials", 
            selectedColor: Color(hex: "#EFEBBC"),
            headerImageName: "infoCardDiamond"
        ),
        AdditionalInfoTabModel(
            title: "Next Steps", 
            selectedColor: Color(hex: "#D5E9C1"),
            headerImageName: "infoCardMap"
        )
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
                        Text("High Yield Properties")
                            .font(.headline)
                        Text("Properties designed to maximize rental income by offering higher-than-average rental yields.")
                            .foregroundColor(.secondary)
                        Text("Prime Location")
                            .font(.headline)
                        Text("Sobha Hartland Greens is a residential complex made up of 6 residential mid-rise buildings and located along the Sobha Hartland Boulevard.")
                            .foregroundColor(.secondary)
                    case 1:
                        HStack(spacing: 0) {
                            Text("Rental Yield")
                                .frame(alignment: .leading)
                            Spacer()
                            Text("5.5%")
                                .frame(alignment: .trailing)
                        }
                        HStack(spacing: 0) {
                            Text("Annual Costs")
                                .frame(alignment: .leading)
                            Spacer()
                            Text("1.5%")
                                .frame(alignment: .trailing)
                        }
                        HStack(spacing: 0) {
                            Text("Annual Net Yield")
                                .frame(alignment: .leading)
                            Spacer()
                            Text("4%")
                                .frame(alignment: .trailing)
                        }
                        Divider()
                        HStack(spacing: 0) {
                            Text("Projected Return")
                                .frame(alignment: .leading)
                                .fontWeight(.bold)
                            Spacer()
                            Text("42.5%")
                                .frame(alignment: .trailing)
                        }
                    case 2:
                        Text("1st Rental Payment")
                            .font(.headline)
                        HStack {
                            Text("Guaranteed")
                                .padding(.vertical, 4)
                                .background(Color.green.opacity(0.2))
                                .cornerRadius(6)
                            Text("60 Days after Funding Closes")
                        }
                        .foregroundColor(.green)
                        Text("Receive Ownership Documents")
                            .font(.headline)
                        Text("Copy of the Title Deed")
                        Text("Share Certificate")
                    default:
                        EmptyView()
                    }
                }
                .padding(16)
                .background(Color.white)
                .cornerRadius(16, corners: [.bottomLeft, .bottomRight, .topRight])
                .overlay(
                   UnevenRoundedRectangle(topLeadingRadius: 0, bottomLeadingRadius: 18, bottomTrailingRadius: 18, topTrailingRadius: 18)
                    .stroke(Color(.sand8), lineWidth: 1)
                )
            }
            .padding(.vertical, 16)
            .background(Color(white: 0.96))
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


