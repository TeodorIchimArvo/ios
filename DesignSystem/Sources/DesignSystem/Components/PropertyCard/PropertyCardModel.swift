//
//  PropertyCardModel.swift
//  DesignSystem
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI

// MARK: - Investment Strategy Enum
public enum InvestmentStrategy: String, CaseIterable {
    case capitalAppreciation = "High Growth"
    case balanced = "Balanced"
    case highYield = "High Yield"
    
    public var iconName: String {
        switch self {
        case .capitalAppreciation: return "plant_fill"
        case .balanced: return "mingcute_balance"
        case .highYield: return "two_coins"
        }
    }
    
    public var color: Color {
        switch self {
        case .capitalAppreciation: return Color(.filterGreen)
        case .balanced: return Color(.filterBrown)
        case .highYield: return Color(.filterTeal)
        }
    }
}

// MARK: - Property Card Model
public struct PropertyCardModel {
    public let id: String
    public let title: String
    public let specifications: String
    public let location: String
    public let price: String
    public let netRentalYield: String
    public let capitalAppreciation: String
    public let fiveYearReturn: String
    public let fundingPercentage: Double
    public let fundingStatusText: String
    public let likesCount: Int
    public let imageNames: [String]
    public let investmentStrategy: InvestmentStrategy
    public let distanceFromBurjKhalifa: String
    
    public init(
        id: String,
        title: String,
        specifications: String,
        location: String,
        price: String,
        netRentalYield: String,
        capitalAppreciation: String,
        fiveYearReturn: String,
        fundingPercentage: Double,
        fundingStatusText: String,
        likesCount: Int,
        imageNames: [String],
        investmentStrategy: InvestmentStrategy,
        distanceFromBurjKhalifa: String
    ) {
        self.id = id
        self.title = title
        self.specifications = specifications
        self.location = location
        self.price = price
        self.netRentalYield = netRentalYield
        self.capitalAppreciation = capitalAppreciation
        self.fiveYearReturn = fiveYearReturn
        self.fundingPercentage = fundingPercentage
        self.fundingStatusText = fundingStatusText
        self.likesCount = likesCount
        self.imageNames = imageNames
        self.investmentStrategy = investmentStrategy
        self.distanceFromBurjKhalifa = distanceFromBurjKhalifa
    }
}

// MARK: - Property Card Action
public struct PropertyCardAction {
    public let onCardTapped: () -> Void
    public let onLikeTapped: () -> Void
    
    public init(
        onCardTapped: @escaping () -> Void = {},
        onLikeTapped: @escaping () -> Void = {}
    ) {
        self.onCardTapped = onCardTapped
        self.onLikeTapped = onLikeTapped
    }
}
