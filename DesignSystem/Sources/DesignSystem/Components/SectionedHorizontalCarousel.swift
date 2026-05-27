//
//  SectionedHorizontalCarousel.swift
//  DesignSystem
//

import SwiftUI

/// Reusable snap-paged horizontal scroll. Lays out cells in a `LazyHStack`
/// and uses iOS 17+ `.scrollTargetBehavior(.viewAligned)` so each card snaps
/// to the leading edge. The `peek` parameter sets the leading/trailing
/// padding so the first and last cells visibly peek from the container edge.
public struct SectionedHorizontalCarousel<Item: Hashable & Identifiable, Cell: View>: View {

    // MARK: - Properties

    private let items: [Item]
    private let cardWidth: CGFloat
    private let spacing: CGFloat
    private let peek: CGFloat
    @ViewBuilder private let cell: (Item) -> Cell

    // MARK: - Initialization

    /// Creates a sectioned horizontal carousel.
    /// - Parameters:
    ///   - items: The data rendered as snap-aligned cells.
    ///   - cardWidth: The fixed width applied to every cell.
    ///   - spacing: The gap between adjacent cells. Defaults to `12`.
    ///   - peek: The leading/trailing padding so edge cells peek. Defaults to `16`.
    ///   - cell: Builds the view for a single item.
    public init(
        items: [Item],
        cardWidth: CGFloat,
        spacing: CGFloat = 12,
        peek: CGFloat = 16,
        @ViewBuilder cell: @escaping (Item) -> Cell
    ) {
        self.items = items
        self.cardWidth = cardWidth
        self.spacing = spacing
        self.peek = peek
        self.cell = cell
    }

    // MARK: - Body

    public var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: spacing) {
                ForEach(items) { item in
                    cell(item)
                        .frame(width: cardWidth)
                }
            }
            .scrollTargetLayout()
            .padding(.horizontal, peek)
        }
        .scrollTargetBehavior(.viewAligned)
    }
}

// MARK: - Preview

private struct PreviewCard: Hashable, Identifiable {
    let id: Int
    let title: String
    let color: Color
}

#Preview("SectionedHorizontalCarousel") {
    let items: [PreviewCard] = [
        .init(id: 0, title: "Card 1", color: .tabBlue),
        .init(id: 1, title: "Card 2", color: .tabYellow),
        .init(id: 2, title: "Card 3", color: .tabGreen),
        .init(id: 3, title: "Card 4", color: .secondaryOrange4),
        .init(id: 4, title: "Card 5", color: .secondaryBlue4)
    ]

    return VStack(spacing: 24) {
        VStack(alignment: .leading, spacing: 8) {
            Text("Light")
                .font(.blinkerSemiBold(size: 13))
                .padding(.horizontal, 16)
            SectionedHorizontalCarousel(items: items, cardWidth: 220) { item in
                RoundedRectangle(cornerRadius: 16)
                    .fill(item.color)
                    .frame(height: 140)
                    .overlay(
                        Text(item.title)
                            .font(.blinkerSemiBold(size: 18))
                            .foregroundStyle(Color.textDarkGray)
                    )
            }
        }
        .padding(.vertical, 12)
        .background(Color.white)

        VStack(alignment: .leading, spacing: 8) {
            Text("Dark")
                .font(.blinkerSemiBold(size: 13))
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
            SectionedHorizontalCarousel(items: items, cardWidth: 220) { item in
                RoundedRectangle(cornerRadius: 16)
                    .fill(item.color)
                    .frame(height: 140)
                    .overlay(
                        Text(item.title)
                            .font(.blinkerSemiBold(size: 18))
                            .foregroundStyle(Color.textDarkGray)
                    )
            }
        }
        .padding(.vertical, 12)
        .background(Color.black)
    }
    .background(Color.uiBackground)
}
