//
//  PropertyCardModel+API.swift
//  Arvo
//
//  Created by Farid Shabonov on 15.01.2025.
//

import CoreLocation
import DesignSystem
import Foundation
import Networking

extension PropertyCardModel {
    /// Creates PropertyCardModel from PropertyCardAPI
    /// Maps API response structure to existing PropertyCardModel format
    init(from apiModel: PropertyCardAPI) {
        // Convert string ID to UUID - fail if conversion fails to prevent "property not found" errors
        guard let id = UUID(uuidString: apiModel.id) else {
            print("❌ PropertyCardModel+API: Failed to convert property ID '\(apiModel.id)' to UUID")
            fatalError(
                "Invalid property ID format: \(apiModel.id). Property ID must be a valid UUID string."
            )
        }

        // Map coordinates (specs is now optional)
        let lat = apiModel.specs?.coords?.lat ?? 0.0
        let lng = apiModel.specs?.coords?.lng ?? 0.0
        let coordinate = CLLocationCoordinate2D(latitude: lat, longitude: lng)

        // Map title
        let title = apiModel.title

        // Build specifications string from API data
        var specsComponents: [String] = []

        // Bedrooms
        if let bedrooms = apiModel.specs?.bedrooms {
            if bedrooms == 0 {
                specsComponents.append("Studio")
            } else {
                specsComponents.append("\(bedrooms) Bed")
            }
        }

        // Status (rented/available)
        if let rented = apiModel.rented {
            specsComponents.append(rented ? "Rented" : "Available")
        } else {
            // Fallback to status field
            let statusText = apiModel.status.replacingOccurrences(of: "_", with: " ").capitalized
            specsComponents.append(statusText)
        }

        // Area
        if let sizeSqFt = apiModel.specs?.sizeSqFt {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.groupingSeparator = ","
            if let formattedSize = formatter.string(from: NSNumber(value: sizeSqFt)) {
                specsComponents.append("\(formattedSize) Sq Ft.")
            } else {
                specsComponents.append("\(Int(sizeSqFt)) Sq Ft.")
            }
        } else if let sizeSqm = apiModel.specs?.sizeSqm {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.groupingSeparator = ","
            if let formattedSize = formatter.string(from: NSNumber(value: sizeSqm)) {
                specsComponents.append("\(formattedSize) sqm")
            } else {
                specsComponents.append("\(Int(sizeSqm)) sqm")
            }
        }

        let specifications = specsComponents.joined(separator: " | ")

        // Map location (city only, area removed from API)
        let location = apiModel.specs?.city ?? "Dubai"

        // Map price
        let price = apiModel.priceAed ?? 0.0

        // Map property type from specs.type
        let propertyType: PropertyType
        if let typeString = apiModel.specs?.type {
            switch typeString.lowercased() {
            case "studio":
                propertyType = .apartment
            case "1br", "1 br", "1-bedroom":
                propertyType = .apartment
            case "2br", "2 br", "2-bedroom":
                propertyType = .apartment
            case "3br", "3 br", "3-bedroom":
                propertyType = .apartment
            case "penthouse":
                propertyType = .penthouse
            case "villa":
                propertyType = .villa
            case "townhouse":
                propertyType = .townhouse
            default:
                propertyType = .apartment
            }
        } else {
            propertyType = .apartment
        }

        // Format metrics as strings
        let yieldFormatter = NumberFormatter()
        yieldFormatter.numberStyle = .decimal
        yieldFormatter.maximumFractionDigits = 2
        yieldFormatter.minimumFractionDigits = 2

        // Net Rental Yield (grossYield or rentalReturn) - metrics is now optional
        let netRentalYield: String
        if let grossYield = apiModel.metrics?.grossYield {
            netRentalYield =
                "\(yieldFormatter.string(from: NSNumber(value: grossYield)) ?? String(format: "%.2f", grossYield))%"
        } else if let rentalReturn = apiModel.metrics?.rentalReturn {
            netRentalYield =
                "\(yieldFormatter.string(from: NSNumber(value: rentalReturn)) ?? String(format: "%.2f", rentalReturn))%"
        } else {
            netRentalYield = "0.00%"
        }

        // Capital Appreciation (priceGrowth or annualExpectedAppreciation) - metrics is now optional
        let capitalAppreciation: String
        if let priceGrowth = apiModel.metrics?.priceGrowth {
            capitalAppreciation =
                "\(yieldFormatter.string(from: NSNumber(value: priceGrowth)) ?? String(format: "%.2f", priceGrowth))%"
        } else if let annualAppreciation = apiModel.metrics?.annualExpectedAppreciation {
            capitalAppreciation =
                "\(yieldFormatter.string(from: NSNumber(value: annualAppreciation)) ?? String(format: "%.2f", annualAppreciation))%"
        } else {
            capitalAppreciation = "0.00%"
        }

        // Five Year Return - metrics is now optional
        let fiveYearReturn: String
        if let fiveYearReturnValue = apiModel.metrics?.fiveYearReturn {
            fiveYearReturn =
                "\(yieldFormatter.string(from: NSNumber(value: fiveYearReturnValue)) ?? String(format: "%.2f", fiveYearReturnValue))%"
        } else {
            fiveYearReturn = "0.00%"
        }

        // Map funding percentage
        let fundingPercentage = apiModel.funding.percent

        // Map funding status text
        let fundingStatusText: String
        if apiModel.funding.percent >= 100.0 {
            fundingStatusText = "funded"
        } else if apiModel.funding.percent > 0 {
            fundingStatusText = "funding"
        } else {
            fundingStatusText = "available"
        }

        // Likes count (not in API, default to 0)
        let likesCount = 0

        // Map images from API
        // Keep imageNames empty for backward compatibility
        let imageNames: [String] = []
        
        // Map image URLs from API
        var imageURLs: [String] = []
        if let heroImage = apiModel.media.heroImage, !heroImage.isEmpty {
            imageURLs.append(heroImage)
        }
        // Note: API has imagesCount but not full images array in list endpoint
        // Full images will be available in details endpoint
        // If API provides multiple images in future, append them here

        // Map investment strategy (array of strings to enum) - now optional
        // API returns array like ["capital_appreciation", "balanced", "high_yield"]
        // Map first strategy or default to balanced
        let investmentStrategy: InvestmentStrategy
        if let firstStrategy = apiModel.investmentStrategy?.first {
            switch firstStrategy.lowercased() {
            case "capital_appreciation", "capital appreciation", "high growth":
                investmentStrategy = .capitalAppreciation
            case "high_yield", "high yield":
                investmentStrategy = .highYield
            case "balanced":
                investmentStrategy = .balanced
            default:
                investmentStrategy = .balanced
            }
        } else {
            investmentStrategy = .balanced
        }

        // Map distance from Burj Khalifa
        // Calculate distance if coordinates are available, otherwise use default
        let distanceFromBurjKhalifa: String
        if let coords = apiModel.specs?.coords {
            let burjKhalifa = CLLocationCoordinate2D(latitude: 25.1972, longitude: 55.2744)
            let propertyLocation = CLLocationCoordinate2D(
                latitude: coords.lat, longitude: coords.lng)
            let distance = Self.calculateDistance(from: burjKhalifa, to: propertyLocation)
            let distanceKm = String(format: "%.2f", distance)
            distanceFromBurjKhalifa = "\(distanceKm) km away from Burj Khalifa"
        } else {
            distanceFromBurjKhalifa = "Distance not available"
        }

        // Features - not available in list API, use empty array
        // Full features/amenities will be available in details endpoint
        let features: [String] = []

        // Call designated initializer with all mapped values
        self.init(
            id: id,
            coordinate: coordinate,
            title: title,
            specifications: specifications,
            location: location,
            price: price,
            type: propertyType,
            netRentalYield: netRentalYield,
            capitalAppreciation: capitalAppreciation,
            fiveYearReturn: fiveYearReturn,
            fundingPercentage: fundingPercentage,
            fundingStatusText: fundingStatusText,
            likesCount: likesCount,
            imageNames: imageNames,
            imageURLs: imageURLs,
            features: features,
            investmentStrategy: investmentStrategy,
            distanceFromBurjKhalifa: distanceFromBurjKhalifa
        )
    }

    /// Calculate distance between two coordinates in kilometers
    private static func calculateDistance(
        from coord1: CLLocationCoordinate2D, to coord2: CLLocationCoordinate2D
    ) -> Double {
        let location1 = CLLocation(latitude: coord1.latitude, longitude: coord1.longitude)
        let location2 = CLLocation(latitude: coord2.latitude, longitude: coord2.longitude)
        return location1.distance(from: location2) / 1000.0  // Convert meters to kilometers
    }
}
