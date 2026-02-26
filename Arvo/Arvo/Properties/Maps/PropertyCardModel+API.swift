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
            // Error is logged via fatalError below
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

    /// Creates PropertyCardModel from PropertyDetailsAPIResponse (New API Contract)
    /// Maps new API response structure with polygon coordinates and viewed status
    init(from apiModel: PropertyDetailsAPIResponse) {
        // Convert string ID to UUID
        guard let id = UUID(uuidString: apiModel.id) else {
            // Error is logged via fatalError below
            fatalError(
                "Invalid property ID format: \(apiModel.id). Property ID must be a valid UUID string."
            )
        }

        // Use center coordinate for single-point operations
        let coordinate = apiModel.centerCoordinate
        
        // Store polygon coordinates for map rendering
        let polygonCoordinates = apiModel.hasValidPolygon ? apiModel.polygonCoordinates : nil

        // Map title
        let title = apiModel.title

        // Build specifications string from API data
        var specsComponents: [String] = []

        // Bedrooms
        if let bedrooms = apiModel.bedrooms {
            if bedrooms == 0 {
                specsComponents.append("Studio")
            } else {
                specsComponents.append("\(bedrooms) Bed")
            }
        }

        // Status (objectStatus: "rented" or "sold")
        let statusText = apiModel.objectStatus.capitalized
        specsComponents.append(statusText)

        // Area
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        if let formattedArea = formatter.string(from: NSNumber(value: apiModel.area)) {
            specsComponents.append("\(formattedArea) Sq Ft.")
        } else {
            specsComponents.append("\(Int(apiModel.area)) Sq Ft.")
        }

        let specifications = specsComponents.joined(separator: " | ")

        // Map location (extract from title or use default)
        // Title format: "1 Bed in Bloom Towers, Jumeirah Village Circle"
        let location: String
        if let commaIndex = title.lastIndex(of: ",") {
            location = String(title[title.index(after: commaIndex)...]).trimmingCharacters(in: .whitespaces)
        } else {
            location = "Dubai"
        }

        // Map price
        let price = apiModel.price

        // Map property type from bedrooms
        let propertyType: PropertyType
        if let bedrooms = apiModel.bedrooms {
            if bedrooms == 0 {
                propertyType = .apartment  // Studio
            } else if bedrooms <= 2 {
                propertyType = .apartment
            } else {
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

        // Net Rental Yield - not directly available, use 0 or calculate from expFiveYearReturn
        // For now, use a placeholder since API doesn't provide this directly
        let netRentalYield = "0.00%"

        // Capital Appreciation - not directly available, use 0
        let capitalAppreciation = "0.00%"

        // Five Year Return
        let fiveYearReturn = "\(yieldFormatter.string(from: NSNumber(value: apiModel.expFiveYearReturn * 100)) ?? String(format: "%.2f", apiModel.expFiveYearReturn * 100))%"

        // Map funding percentage (funded is 0.0 to 1.0)
        let fundingPercentage = apiModel.funded * 100.0

        // Map funding status text based on status field
        let fundingStatusText: String
        switch apiModel.status {
        case "available":
            fundingStatusText = "available"
        case "funded_processing":
            fundingStatusText = "funding"
        case "funded_closed":
            fundingStatusText = "funded"
        case "exited":
            fundingStatusText = "exited"
        default:
            fundingStatusText = apiModel.status.replacingOccurrences(of: "_", with: " ")
        }

        // Likes count (not in API, default to 0)
        let likesCount = 0

        // Map images from PropertyDetailsAPIResponse
        // Use images array if available, otherwise empty array
        let imageNames: [String] = []
        let imageURLs: [String] = apiModel.images ?? []

        // Map investment strategy - infer from status and metrics
        let investmentStrategy: InvestmentStrategy
        if apiModel.expFiveYearReturn > 0.5 {
            investmentStrategy = .capitalAppreciation
        } else if apiModel.expFiveYearReturn > 0.3 {
            investmentStrategy = .balanced
        } else {
            investmentStrategy = .highYield
        }

        // Map distance from landmark
        // Use API-provided distance if available, otherwise calculate from coordinates
        let distanceFromBurjKhalifa: String
        if apiModel.landmark.distance > 0 {
            let distanceKm = String(format: "%.2f", apiModel.landmark.distance)
            distanceFromBurjKhalifa = "\(distanceKm) km away from \(apiModel.landmark.name)"
        } else if apiModel.hasValidPolygon {
            let burjKhalifa = CLLocationCoordinate2D(latitude: 25.1972, longitude: 55.2744)
            let distance = Self.calculateDistance(from: burjKhalifa, to: apiModel.centerCoordinate)
            let distanceKm = String(format: "%.2f", distance)
            distanceFromBurjKhalifa = "\(distanceKm) km away from Burj Khalifa"
        } else {
            distanceFromBurjKhalifa = "Distance not available"
        }

        // Features - not available in new API structure
        let features: [String] = []

        // Handle exited property data
        let exitedData: ExitedPropertyData?
        if apiModel.status == "exited",
           let propertyCost = apiModel.propertyCost,
           let dateString = apiModel.date,
           let propertySalesPrice = apiModel.propertySalesPrice,
           let salesDateString = apiModel.salesDate,
           let rentPaid = apiModel.rentPaid,
           let totalReturn = apiModel.totalReturn {
            
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd"
            dateFormatter.timeZone = TimeZone(identifier: "UTC")
            
            if let date = dateFormatter.date(from: dateString),
               let salesDate = dateFormatter.date(from: salesDateString) {
                exitedData = ExitedPropertyData(
                    propertyCost: propertyCost,
                    date: date,
                    propertySalesPrice: propertySalesPrice,
                    salesDate: salesDate,
                    rentPaid: rentPaid,
                    totalReturn: totalReturn
                )
            } else {
                exitedData = nil
            }
        } else {
            exitedData = nil
        }

        // Call designated initializer with all mapped values
        self.init(
            id: id,
            coordinate: coordinate,
            polygonCoordinates: polygonCoordinates,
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
            distanceFromBurjKhalifa: distanceFromBurjKhalifa,
            exitedData: exitedData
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
