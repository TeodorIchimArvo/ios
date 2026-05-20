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
        case .capitalAppreciation: "plant_fill"
        case .balanced: "mingcute_balance"
        case .highYield: "two_coins"
        }
    }

    public var color: Color {
        switch self {
        case .capitalAppreciation: Color(.filterGreen)
        case .balanced: Color(.filterBrown)
        case .highYield: Color(.filterTeal)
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

// MARK: - Property API Source

/// Where the card originated. Lets consumers route a tap to the correct
/// detail endpoint when several upstream APIs feed the same list.
public enum PropertyAPISource: String, Hashable, Sendable {
    /// Supabase Edge (`/functions/v1/properties`) — includes mocked
    /// scenarios merged in by `PropertiesService.appendMockData`.
    case supabaseEdge
    /// Arvo backend-core (Fly.dev `/properties`).
    case backendCore
}

// MARK: - Property Card Model

public struct PropertyCardModel: Identifiable, Hashable {
    public let id: UUID
    public let coordinate: CLLocationCoordinate2D
    public let polygonCoordinates: [CLLocationCoordinate2D]? // Optional polygon coordinates for map rendering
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
    public let imageNames: [String] // Deprecated: kept for backward compatibility
    public let imageURLs: [String] // Remote image URLs from API
    public let investmentStrategy: InvestmentStrategy
    public let distanceFromBurjKhalifa: String
    public let exitedData: ExitedPropertyData? // Optional data for exited properties
    public let apiSource: PropertyAPISource? // Upstream that produced this card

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
        features _: [String],
        investmentStrategy: InvestmentStrategy,
        distanceFromBurjKhalifa: String,
        exitedData: ExitedPropertyData? = nil,
        apiSource: PropertyAPISource? = nil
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
        self.apiSource = apiSource
    }

    // MARK: - Hashable Implementation

    /// Use only id for hashing to ensure consistency with PropertiesNavigation
    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.id == rhs.id
    }

    public enum PropertyType: String, CaseIterable {
        case apartment = "Apartment"
        case villa = "Villa"
        case townhouse = "Townhouse"
        case penthouse = "Penthouse"

        var icon: String {
            switch self {
            case .apartment: "building.2.fill"
            case .villa: "house.fill"
            case .townhouse: "building.2.crop.circle.fill"
            case .penthouse: "crown.fill"
            }
        }

        var color: UIColor {
            switch self {
            case .apartment: UIColor.systemBlue
            case .villa: UIColor.systemGreen
            case .townhouse: UIColor.systemOrange
            case .penthouse: UIColor.systemPurple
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
