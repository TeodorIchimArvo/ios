//
//  PropertyImageSection.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 09.11.2025.
//

import SwiftUI

/// Displays property image with investment strategy icon overlay
struct PropertyImageSection: View {
    // MARK: - Properties

    private let imageURL: URL?
    private let investmentStrategy: InvestmentStrategy

    // MARK: - Design Constants

    private let imageSize: CGFloat = 80
    private let imageCornerRadius: CGFloat = 8

    // MARK: - Initialization

    init(imageURL: URL?, investmentStrategy: InvestmentStrategy) {
        self.imageURL = imageURL
        self.investmentStrategy = investmentStrategy
    }

    // MARK: - Body

    var body: some View {
        ZStack(alignment: .topLeading) {
            propertyImage

            // Investment Strategy Icon - Top Left (matching PropertyCard)
            VStack {
                HStack {
                    LeafIcon(
                        iconName: investmentStrategy.iconName,
                        color: investmentStrategy.color,
                        imageOffset: CGPoint(x: -4, y: -2)
                    )

                    Spacer()
                }
                .padding(.top, 0)
                .padding(.leading, 0)

                Spacer()
            }
        }
        .frame(width: imageSize, height: imageSize)
    }

    // MARK: - Subviews

    private var propertyImage: some View {
        AsyncImage(url: imageURL) { phase in
            switch phase {
            case .empty:
                Color.gray.opacity(0.1)
                    .overlay(ProgressView().tint(.primaryOrange))
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            case .failure:
                Color.gray.opacity(0.1)
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.secondaryGray)
                    )
            @unknown default:
                Color.gray.opacity(0.1)
            }
        }
        .frame(width: imageSize, height: imageSize)
        .clipShape(RoundedRectangle(cornerRadius: imageCornerRadius))
    }
}
