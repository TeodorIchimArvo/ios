//
//  CartItemCard.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 20.01.2025.
//

import SwiftUI

// MARK: - Cart Item Card Component
public struct CartItemCard: View {
    // MARK: - Properties
    let propertyName: String
    let propertyImageURL: String?
    let propertyImageName: String?
    let annualIncome: Double
    let bricksPoints: Int
    let investmentAmount: Double
    let investmentStrategy: InvestmentStrategy
    let onDelete: () -> Void
    let onDecrementInvestment: () -> Void
    let onIncrementInvestment: () -> Void

    // MARK: - Initialization
    public init(
        propertyName: String,
        propertyImageURL: String? = nil,
        propertyImageName: String? = nil,
        annualIncome: Double,
        bricksPoints: Int,
        investmentAmount: Double,
        investmentStrategy: InvestmentStrategy,
        onDelete: @escaping () -> Void,
        onDecrementInvestment: @escaping () -> Void,
        onIncrementInvestment: @escaping () -> Void
    ) {
        self.propertyName = propertyName
        self.propertyImageURL = propertyImageURL
        self.propertyImageName = propertyImageName
        self.annualIncome = annualIncome
        self.bricksPoints = bricksPoints
        self.investmentAmount = investmentAmount
        self.investmentStrategy = investmentStrategy
        self.onDelete = onDelete
        self.onDecrementInvestment = onDecrementInvestment
        self.onIncrementInvestment = onIncrementInvestment
    }

    // MARK: - Body
    public var body: some View {
        VStack(alignment: .leading) {
            HStack {
                propertyImageThumbnail

                // Property name with delete button on same row - vertically centered with image
                titleRow
            }
            // Annual Income and Bricks Points - below property name, leading-aligned
            incomeAndPointsRow
                .frame(alignment: .leading)
                .padding(.top, 8)
            investmentAmountSection
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }

    // MARK: - Property Image Thumbnail
    private var propertyImageThumbnail: some View {
        ZStack(alignment: .topLeading) {
            // Property image
            Group {
                if let imageURL = propertyImageURL, let url = URL(string: imageURL) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .empty, .failure:
                            CartItemImagePlaceholder()
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        @unknown default:
                            CartItemImagePlaceholder()
                        }
                    }
                } else if let imageName = propertyImageName {
                    Image(imageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    CartItemImagePlaceholder()
                }
            }

            // Leaf icon overlay - positioned at top-left with 8pt padding
            LeafIcon(
                iconName: investmentStrategy.iconName,
                color: investmentStrategy.color,
                imageOffset: CGPoint(x: -4, y: -2)
            )
            .padding(8)
        }
        .frame(width: 80, height: 80)
        .cornerRadius(8)
        .clipped()
    }

    // MARK: - Title Row
    private var titleRow: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            // Property title - left-aligned, single line with ellipsis
            Text(propertyName)
                .font(.blinkerSemiBold(size: 18))
                .foregroundStyle(Color.black)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity, alignment: .leading)
                .multilineTextAlignment(.leading)

            // Delete button - right side of same row
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.darkGray)
            }
            .padding(.leading, 8)
        }
    }

    // MARK: - Annual Income and Bricks Points Row
    private var incomeAndPointsRow: some View {
        HStack(spacing: 16) {
            // Annual Income section
            VStack(alignment: .leading, spacing: 2) {
                Text("Annual Income")
                    .font(.blinker(size: 10))
                    .foregroundStyle(Color.gray)

                CurrencyText.semiBold(
                    value: annualIncome,
                    size: 14,
                    color: .black
                )
            }
            .frame(alignment: .leading)

            Spacer()
            // Bricks Points section with orange square icon
            VStack(alignment: .leading, spacing: 2) {
                Text("Bricks Points")
                    .font(.blinker(size: 10))
                    .foregroundStyle(Color.gray)

                HStack(spacing: 4) {
                    // Orange square icon - 12x12, 2pt corner radius
                    Image.arvoLogo
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 12, height: 12)
                    Text("\(bricksPoints) pts")
                        .font(.blinkerSemiBold(size: 14))
                        .foregroundStyle(Color.black)
                }
            }
            .frame(alignment: .center)
        }
    }

    // MARK: - Investment Amount Section
    private var investmentAmountSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Investment Amount")
                .font(.blinker(size: 10))
                .foregroundStyle(Color.gray)

            // Controls row - minus, amount, plus
            HStack(spacing: 8) {
                // Minus button - 32x32, light gray background
                Button(action: onDecrementInvestment) {
                    Image(systemName: "minus")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.darkGray)
                        .frame(width: 32, height: 32)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(6)
                }

                // Investment amount display - centered between buttons, expands to fill available space
                CurrencyText.semiBold(
                    value: investmentAmount,
                    size: 16,
                    color: .black
                )
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)

                // Plus button - 32x32, light gray background
                Button(action: onIncrementInvestment) {
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Color.darkGray)
                        .frame(width: 32, height: 32)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(6)
                }
            }
            .background(Color.investmentAmountBackground)
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .cornerRadius(8)
    }
}

// MARK: - Property Image Placeholder
private struct CartItemImagePlaceholder: View {
    var body: some View {
        ZStack {
            Color.gray.opacity(0.2)
            Image(systemName: "house.fill")
                .font(.system(size: 24))
                .foregroundStyle(Color.gray)
        }
    }
}

// MARK: - Previews
#Preview("Cart Item Card") {
    CartItemCard(
        propertyName: "1 Bed in Canal Front Residences 4, Dubai Water Canal",
        propertyImageURL: nil as String?,
        propertyImageName: nil as String?,
        annualIncome: 500,
        bricksPoints: 40,
        investmentAmount: 6000,
        investmentStrategy: InvestmentStrategy.highYield,
        onDelete: {},
        onDecrementInvestment: {},
        onIncrementInvestment: {}
    )
    .padding()
}

#Preview("Cart Item Card with Long Title") {
    CartItemCard(
        propertyName: "1 Bed in Fairways North Tower, The Greens and Views",
        propertyImageURL: nil as String?,
        propertyImageName: nil as String?,
        annualIncome: 500,
        bricksPoints: 40,
        investmentAmount: 12000,
        investmentStrategy: InvestmentStrategy.balanced,
        onDelete: {},
        onDecrementInvestment: {},
        onIncrementInvestment: {}
    )
    .padding()
}

#Preview("High Yield Strategy") {
    CartItemCard(
        propertyName: "1 Bed in Canal Front Residences",
        propertyImageURL: nil as String?,
        propertyImageName: nil as String?,
        annualIncome: 500,
        bricksPoints: 40,
        investmentAmount: 6000,
        investmentStrategy: InvestmentStrategy.highYield,
        onDelete: {},
        onDecrementInvestment: {},
        onIncrementInvestment: {}
    )
    .padding()
}

#Preview("Capital Appreciation Strategy") {
    CartItemCard(
        propertyName: "1 Bed in Fairways North Tower",
        propertyImageURL: nil as String?,
        propertyImageName: nil as String?,
        annualIncome: 1500,
        bricksPoints: 180,
        investmentAmount: 18000,
        investmentStrategy: InvestmentStrategy.capitalAppreciation,
        onDelete: {},
        onDecrementInvestment: {},
        onIncrementInvestment: {}
    )
    .padding()
}
