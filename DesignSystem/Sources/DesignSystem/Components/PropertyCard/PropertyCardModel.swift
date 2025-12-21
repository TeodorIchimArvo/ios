//
//  PropertyCardModel.swift
//  DesignSystem
//
//  Created by Konrad on 15.01.2025.
//

import CoreLocation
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

// MARK: - Exited Property Data
public struct ExitedPropertyData {
    public let propertyCost: Double
    public let date: Date
    public let propertySalesPrice: Double
    public let salesDate: Date
    public let rentPaid: Double
    public let totalReturn: Double

    public init(
        propertyCost: Double,
        date: Date,
        propertySalesPrice: Double,
        salesDate: Date,
        rentPaid: Double,
        totalReturn: Double
    ) {
        self.propertyCost = propertyCost
        self.date = date
        self.propertySalesPrice = propertySalesPrice
        self.salesDate = salesDate
        self.rentPaid = rentPaid
        self.totalReturn = totalReturn
    }
}

// MARK: - Property Card Model
public struct PropertyCardModel: Identifiable, Hashable {
    public let id: UUID
    public let coordinate: CLLocationCoordinate2D
    public let polygonCoordinates: [CLLocationCoordinate2D]?  // Optional polygon coordinates for map rendering
    public let title: String
    public let specifications: String
    public let location: String
    public let price: Double
    public let type: PropertyType
    public let netRentalYield: String
    public let capitalAppreciation: String
    public let fiveYearReturn: String
    public let fundingPercentage: Double
    public let fundingStatusText: String
    public let likesCount: Int
    public let imageNames: [String]  // Deprecated: kept for backward compatibility
    public let imageURLs: [String]  // Remote image URLs from API
    public let investmentStrategy: InvestmentStrategy
    public let distanceFromBurjKhalifa: String
    public let exitedData: ExitedPropertyData?  // Optional data for exited properties

    public init(
        id: UUID,
        coordinate: CLLocationCoordinate2D,
        polygonCoordinates: [CLLocationCoordinate2D]? = nil,
        title: String,
        specifications: String,
        location: String,
        price: Double,
        type: PropertyType,
        netRentalYield: String,
        capitalAppreciation: String,
        fiveYearReturn: String,
        fundingPercentage: Double,
        fundingStatusText: String,
        likesCount: Int,
        imageNames: [String] = [],
        imageURLs: [String] = [],
        features: [String],
        investmentStrategy: InvestmentStrategy,
        distanceFromBurjKhalifa: String,
        exitedData: ExitedPropertyData? = nil
    ) {
        self.id = id
        self.coordinate = coordinate
        self.polygonCoordinates = polygonCoordinates
        self.title = title
        self.specifications = specifications
        self.location = location
        self.price = price
        self.type = type
        self.netRentalYield = netRentalYield
        self.capitalAppreciation = capitalAppreciation
        self.fiveYearReturn = fiveYearReturn
        self.fundingPercentage = fundingPercentage
        self.fundingStatusText = fundingStatusText
        self.likesCount = likesCount
        self.imageNames = imageNames
        self.imageURLs = imageURLs
        self.investmentStrategy = investmentStrategy
        self.distanceFromBurjKhalifa = distanceFromBurjKhalifa
        self.exitedData = exitedData
    }
    
    // MARK: - Hashable Implementation
    // Use only id for hashing to ensure consistency with PropertiesNavigation
    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    public static func == (lhs: PropertyCardModel, rhs: PropertyCardModel) -> Bool {
        lhs.id == rhs.id
    }

    public enum PropertyType: String, CaseIterable {
        case apartment = "Apartment"
        case villa = "Villa"
        case townhouse = "Townhouse"
        case penthouse = "Penthouse"

        var icon: String {
            switch self {
            case .apartment: return "building.2.fill"
            case .villa: return "house.fill"
            case .townhouse: return "building.2.crop.circle.fill"
            case .penthouse: return "crown.fill"
            }
        }

        var color: UIColor {
            switch self {
            case .apartment: return UIColor.systemBlue
            case .villa: return UIColor.systemGreen
            case .townhouse: return UIColor.systemOrange
            case .penthouse: return UIColor.systemPurple
            }
        }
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
