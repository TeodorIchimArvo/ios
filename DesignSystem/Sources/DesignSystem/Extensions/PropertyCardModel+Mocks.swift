//
//  PropertyCardModel+Mocks.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 14.09.2025.
//

import CoreLocation

public extension PropertyCardModel {
    static let mockedFirstProperty: PropertyCardModel  = .init(
            id: UUID(),
            coordinate: CLLocationCoordinate2D(latitude: 25.1972, longitude: 55.2744),
            title: "1BR Apartment, Tower A, Downtown",
            specifications: "1 Bed | Rented | 1,001 Sq Ft.",
            location: "Dubai",
            price: 1_168_000,
            type: .penthouse,
            netRentalYield: "6.44%",
            capitalAppreciation: "9.86%",
            fiveYearReturn: "48.51%",
            fundingPercentage: 69.0,
            fundingStatusText: "funded",
            likesCount: 153,
            imageNames: ["property-preview-1", "property-preview-2", "property-preview-3"],
            features: ["3 Bedrooms", "2 Bathrooms", "City View", "Gym Access"],
            investmentStrategy: .capitalAppreciation,
            distanceFromBurjKhalifa: "1.45 km away from Burj Khalifa"
        )
    static let mockedSecondProperty: PropertyCardModel  = .init(
            id: UUID(),
            coordinate: CLLocationCoordinate2D(latitude: 25.2048, longitude: 55.2708),
            title: "2BR Apartment, Tower B, Marina",
            specifications: "2 Bed | Available | 1,500 Sq Ft.",
            location: "Dubai",
            price: 2_200_000,
            type: .apartment,
            netRentalYield: "5.8%",
            capitalAppreciation: "12.3%",
            fiveYearReturn: "52.1%",
            fundingPercentage: 45.0,
            fundingStatusText: "funded",
            likesCount: 89,
            imageNames: ["property-preview-2", "property-preview-3"],
            features: ["2 Bedrooms", "2 Bathrooms", "Pool View", "Balcony"],
            investmentStrategy: .balanced,
            distanceFromBurjKhalifa: "3.2 km away from Burj Khalifa"
        )
    static let mockedThirdProperty: PropertyCardModel  = .init(
            id: UUID(),
            coordinate: CLLocationCoordinate2D(latitude: 25.1881, longitude: 55.2796),
            title: "Studio Apartment, Tower C, Business Bay",
            specifications: "Studio | Rented | 650 Sq Ft.",
            location: "Dubai",
            price: 850_000,
            type: .villa,
            netRentalYield: "7.2%",
            capitalAppreciation: "8.1%",
            fiveYearReturn: "41.3%",
            fundingPercentage: 78.0,
            fundingStatusText: "funded",
            likesCount: 234,
            imageNames: ["property-preview-3"],
            features: ["4 Bedrooms", "3 Bathrooms", "Private Pool", "Garden"],
            investmentStrategy: .highYield,
            distanceFromBurjKhalifa: "2.1 km away from Burj Khalifa"
        )
    static let mockedForthProperty: PropertyCardModel  = .init(
            id: UUID(),
            coordinate: CLLocationCoordinate2D(latitude: 25.2284, longitude: 55.2603),
            title: "3BR Apartment, Tower D, JBR",
            specifications: "3 Bed | Available | 2,200 Sq Ft.",
            location: "Dubai",
            price: 3_500_000,
            type: .apartment,
            netRentalYield: "4.9%",
            capitalAppreciation: "15.2%",
            fiveYearReturn: "58.7%",
            fundingPercentage: 32.0,
            fundingStatusText: "funded",
            likesCount: 67,
            imageNames: ["property-preview-3", "property-preview-2", "property-preview-1", "property-preview-3"],
            features: ["1 Bedroom", "1 Bathroom", "Marina View", "Beach Access"],
            investmentStrategy: .capitalAppreciation,
            distanceFromBurjKhalifa: "8.5 km away from Burj Khalifa"
        )
    static let mockedFifthProperty: PropertyCardModel  = .init(
            id: UUID(),
            coordinate: CLLocationCoordinate2D(latitude: 25.0657, longitude: 55.1713),
            title: "1BR Apartment, Tower E, Downtown",
            specifications: "1 Bed | Rented | 950 Sq Ft.",
            location: "Dubai",
            price: 1_100_000,
            type: .townhouse,
            netRentalYield: "6.8%",
            capitalAppreciation: "10.4%",
            fiveYearReturn: "49.2%",
            fundingPercentage: 85.0,
            fundingStatusText: "funded",
            likesCount: 198,
            imageNames: ["property-preview-1", "property-preview-2"],
            features: ["2 Bedrooms", "2 Bathrooms", "Beach View", "Private Beach Access"],
            investmentStrategy: .balanced,
            distanceFromBurjKhalifa: "0.8 km away from Burj Khalifa"
        )
}

