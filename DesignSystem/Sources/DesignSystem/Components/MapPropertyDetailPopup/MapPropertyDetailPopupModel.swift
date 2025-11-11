//
//  MapPropertyDetailPopupModel.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 09.11.2025.
//

import Foundation
import SwiftUI

// MARK: - Property Status

public enum PropertyStatus: String, Hashable {
    case available = "Available"
    case vacant = "Vacant"
    case occupied = "Occupied"
    case reserved = "Reserved"
}

// MARK: - Map Property Detail Popup Model

/// Model representing property information displayed in the detail popup
public struct MapPropertyDetailPopupModel {
    private let propertyTitle: String
    private let propertyDistance: String
    private let propertyBedrooms: Int
    private let propertyBathrooms: Int
    private let propertyArea: String
    private let propertyPrice: Double
    private let rentalReturn: String
    private let priceGrowth: String
    private let imageURLs: [URL]
    private let propertyIsNew: Bool
    private let propertyStatus: [PropertyStatus]
    private let propertyInvestmentStrategy: InvestmentStrategy

    // MARK: - Initialization

    public init(
        title: String,
        distance: String,
        bedrooms: Int,
        bathrooms: Int,
        area: String,
        price: Double,
        rentalReturn: String,
        priceGrowth: String,
        imageURLs: [URL],
        isNew: Bool = false,
        status: [PropertyStatus] = [],
        investmentStrategy: InvestmentStrategy = .balanced
    ) {
        self.propertyTitle = title
        self.propertyDistance = distance
        self.propertyBedrooms = bedrooms
        self.propertyBathrooms = bathrooms
        self.propertyArea = area
        self.propertyPrice = price
        self.rentalReturn = rentalReturn
        self.priceGrowth = priceGrowth
        self.imageURLs = imageURLs
        self.propertyIsNew = isNew
        self.propertyStatus = status
        self.propertyInvestmentStrategy = investmentStrategy
    }

    // MARK: - Convenience Initializer

    /// Creates a popup model with string-based image URLs
    public init(
        title: String,
        distance: String,
        bedrooms: Int,
        bathrooms: Int,
        area: String,
        price: Double,
        rentalReturn: String,
        priceGrowth: String,
        imageURLStrings: [String],
        isNew: Bool = false,
        status: [PropertyStatus] = [],
        investmentStrategy: InvestmentStrategy = .balanced
    ) {
        self.propertyTitle = title
        self.propertyDistance = distance
        self.propertyBedrooms = bedrooms
        self.propertyBathrooms = bathrooms
        self.propertyArea = area
        self.propertyPrice = price
        self.rentalReturn = rentalReturn
        self.priceGrowth = priceGrowth
        self.imageURLs = imageURLStrings.compactMap { URL(string: $0) }
        self.propertyIsNew = isNew
        self.propertyStatus = status
        self.propertyInvestmentStrategy = investmentStrategy
    }

    // MARK: - Public Accessors

    public func title() -> String {
        propertyTitle
    }

    public func distance() -> String {
        propertyDistance
    }

    public func bedrooms() -> Int {
        propertyBedrooms
    }

    public func bathrooms() -> Int {
        propertyBathrooms
    }

    public func area() -> String {
        propertyArea
    }

    public func price() -> Double {
        propertyPrice
    }

    public func rentalYield() -> String {
        rentalReturn
    }

    public func growth() -> String {
        priceGrowth
    }

    public func images() -> [URL] {
        imageURLs
    }

    public func primaryImage() -> URL? {
        imageURLs.first
    }

    public func isNew() -> Bool {
        propertyIsNew
    }

    public func status() -> [PropertyStatus] {
        propertyStatus
    }

    public func investmentStrategy() -> InvestmentStrategy {
        propertyInvestmentStrategy
    }
}

// MARK: - Mock Data

extension MapPropertyDetailPopupModel {
    /// Creates a mock model for previews and testing
    public static func mock() -> MapPropertyDetailPopupModel {
        MapPropertyDetailPopupModel(
            title: "1BR Apartment, Tower A, Jumeirah Third",
            distance: "1.45 km Away From Burj Khalifa",
            bedrooms: 3,
            bathrooms: 1,
            area: "1,002 sq. ft.",
            price: 2_000_000,
            rentalReturn: "6.32%",
            priceGrowth: "+12.32",
            imageURLStrings: [
                "https://assets.savills.com/properties/UAEGYVI26836S/NBL08742HDR_l_gal.jpg"
            ],
            isNew: false,
            status: [.available, .vacant],
            investmentStrategy: .capitalAppreciation
        )
    }

    /// Creates a mock model without new badge
    public static func mockWithoutBadge() -> MapPropertyDetailPopupModel {
        MapPropertyDetailPopupModel(
            title: "Modern Villa",
            distance: "50 km Away From Dubai Mall",
            bedrooms: 4,
            bathrooms: 5,
            area: "3,200 sq. ft.",
            price: 4_500_000,
            rentalReturn: "5.80%",
            priceGrowth: "+15.00",
            imageURLStrings: [
                "https://assets.savills.com/properties/UAEGYVI26836S/NBL08742HDR_l_gal.jpg"
            ],
            isNew: false,
            status: [.occupied],
            investmentStrategy: .highYield
        )
    }
}
