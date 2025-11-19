//
//  PropertiesAPIResponse.swift
//  Networking
//
//  Created by Farid Shabonov on 15.01.2025.
//

import Foundation

// MARK: - Properties List Response
public struct PropertiesListResponse: Codable {
    public let items: [PropertyCardAPI]

    public init(items: [PropertyCardAPI]) {
        self.items = items
    }
}

// MARK: - Property Card API Model
public struct PropertyCardAPI: Codable {
    public let id: String
    public let title: String
    public let classification: String?
    public let status: String  // "available" | "funded_processing" | ...
    public let rented: Bool?
    public let badges: PropertyBadges
    public let specs: PropertySpecs?
    public let priceAed: Double?
    public let metrics: PropertyMetrics?
    public let pricing: PropertyPricing?
    public let funding: PropertyFunding
    public let media: PropertyMedia
    public let investmentStrategy: [String]?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case classification
        case status
        case rented
        case badges
        case specs
        case priceAed
        case metrics
        case pricing
        case funding
        case media
        case investmentStrategy
    }
}

// MARK: - Property Badges (for list endpoint)
public struct PropertyBadges: Codable {
    public let custom: [PropertyCardCustomBadge]?

    enum CodingKeys: String, CodingKey {
        case custom
    }
}

// MARK: - Property Card Custom Badge (for list endpoint)
public struct PropertyCardCustomBadge: Codable {
    public let title: String
    public let description: String?
    public let iconSvg: String?
    public let data: PropertyCardBadgeData?

    enum CodingKeys: String, CodingKey {
        case title
        case description
        case iconSvg
        case data
    }
}

// MARK: - Property Card Badge Data (for list endpoint)
public struct PropertyCardBadgeData: Codable {
    public let price: Double?

    enum CodingKeys: String, CodingKey {
        case price
    }
}

// MARK: - Property Specs
public struct PropertySpecs: Codable {
    public let bedrooms: Int?
    public let bathrooms: Int?
    public let sizeSqm: Double?
    public let sizeSqFt: Double?
    public let city: String?
    public let area: String?
    public let coords: PropertyCoords?
    public let type: String?  // "studio", "1BR", ...

    enum CodingKeys: String, CodingKey {
        case bedrooms
        case bathrooms
        case sizeSqm
        case sizeSqFt
        case city
        case area
        case coords
        case type
    }
}

// MARK: - Property Coordinates
public struct PropertyCoords: Codable {
    public let lat: Double
    public let lng: Double
}

// MARK: - Property Metrics
public struct PropertyMetrics: Codable {
    public let grossYield: Double?
    public let rentalReturn: Double?
    public let priceGrowth: Double?
    public let annualExpectedAppreciation: Double?
    public let fiveYearReturn: Double?
    public let pricePerSquareFt: Double?

    enum CodingKeys: String, CodingKey {
        case grossYield
        case rentalReturn
        case priceGrowth
        case annualExpectedAppreciation
        case fiveYearReturn
        case pricePerSquareFt
    }
}

// MARK: - Property Pricing
public struct PropertyPricing: Codable {
    public let percentDiscountComparedToAverage: Double?

    enum CodingKeys: String, CodingKey {
        case percentDiscountComparedToAverage
    }
}

// MARK: - Property Funding
public struct PropertyFunding: Codable {
    public let fundedAmount: Double
    public let totalAmount: Double?
    public let percent: Double
    public let avgInvestment: Double?
    public let investors: Int?

    enum CodingKeys: String, CodingKey {
        case fundedAmount
        case totalAmount
        case percent
        case avgInvestment
        case investors
    }
}

// MARK: - Property Media
public struct PropertyMedia: Codable {
    public let heroImage: String?
    public let imagesCount: Int

    enum CodingKeys: String, CodingKey {
        case heroImage
        case imagesCount
    }
}
