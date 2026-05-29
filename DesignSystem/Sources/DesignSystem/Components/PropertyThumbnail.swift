//
//  PropertyThumbnail.swift
//  DesignSystem
//
//  The 64×64 rounded property photo with an optional investment-strategy leaf
//  overlay. Shared by `PropertyThumbnailRow` (beds / area specs) and
//  `PropertyFundingRow` (invested / total funding).
//

import SwiftUI

/// A 64×64 rounded property photo with an optional strategy-leaf overlay.
public struct PropertyThumbnail: View {

    // MARK: - Properties

    private let imageURL: URL?
    private let investmentStrategy: InvestmentStrategy?

    // MARK: - Design Constants

    private let size: CGFloat = 64
    private let cornerRadius: CGFloat = 12

    // MARK: - Initialization

    /// Creates a property thumbnail.
    /// - Parameters:
    ///   - imageURL: Remote URL for the property photo. `nil` shows a placeholder.
    ///   - investmentStrategy: When provided, overlays the strategy leaf icon.
    public init(imageURL: URL?, investmentStrategy: InvestmentStrategy? = nil) {
        self.imageURL = imageURL
        self.investmentStrategy = investmentStrategy
    }

    // MARK: - Body

    public var body: some View {
        ZStack(alignment: .topLeading) {
            AsyncImage(url: imageURL) { phase in
                content(for: phase)
            }
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))

            strategyOverlay
        }
        .frame(width: size, height: size)
    }

    // MARK: - Subviews

    @ViewBuilder
    private func content(for phase: AsyncImagePhase) -> some View {
        switch phase {
        case .success(let image):
            image
                .resizable()
                .aspectRatio(contentMode: .fill)
        default:
            placeholder
        }
    }

    private var placeholder: some View {
        Color.coolGray20
    }

    @ViewBuilder
    private var strategyOverlay: some View {
        if let investmentStrategy {
            LeafIcon(
                iconName: investmentStrategy.iconName,
                color: investmentStrategy.color,
                imageOffset: CGPoint(x: -4, y: -2)
            )
        }
    }
}
