//
//  PropertiesAPIResponse.swift
//  Networking
//
//  Created by Farid Shabonov on 15.01.2025.
//

import Foundation
import CoreLocation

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

// MARK: - Properties List Response V2 (New API Contract)
// Expected JSON structure:
// {
//   "data": [
//     {
//       "id": "uuid-string",
//       "title": "string",
//       "description": "string",
//       "status": "available" | "funded_processing" | "funded_closed" | "exited",
//       "objectStatus": "rented" | "sold",
//       "bedrooms": Int?,
//       "bathrooms": Int?,
//       "area": Double,
//       "landmark": { "name": "string", "distance": Double },
//       "price": Double,
//       "expFiveYearReturn": Double,
//       "funded": Double (0.0 to 1.0),
//       "coordinates": [[Double, Double]], // [longitude, latitude] pairs
//       "viewed": Bool,
//       "propertyCost": Double? (exited only),
//       "date": String? (exited only),
//       "propertySalesPrice": Double? (exited only),
//       "salesDate": String? (exited only),
//       "rentPaid": Double? (exited only),
//       "totalReturn": Double? (exited only),
//       "investors": Int? (funded_processing only)
//     }
//   ]
// }
public struct PropertiesListResponseV2: Codable {
    public let data: [PropertyDetailsAPIResponse]

    public init(data: [PropertyDetailsAPIResponse]) {
        self.data = data
    }
}

// MARK: - Property Details API Response (New API Contract)
// Model structure matches the JSON format provided in the original implementation prompt
// All field names match JSON keys exactly (using CodingKeys enum)
// Required fields: id, title, description, status, objectStatus, area, landmark, price, expFiveYearReturn, funded, coordinates, viewed
// Optional fields: bedrooms, bathrooms, images, propertyCost, date, propertySalesPrice, salesDate, rentPaid, totalReturn, investors
public struct PropertyDetailsAPIResponse: Codable {
    public let id: String
    public let title: String
    public let description: String
    public let status: String  // "available", "funded_processing", "funded_closed", "exited"
    public let objectStatus: String  // "rented", "sold"
    public let bedrooms: Int?
    public let bathrooms: Int?
    public let area: Double
    public let landmark: LandmarkInfo
    public let price: Double
    public let expFiveYearReturn: Double
    public let funded: Double  // 0.0 to 1.0 representing funding percentage
    public let coordinates: [[Double]]  // Array of [longitude, latitude] pairs
    public let viewed: Bool
    public let images: [String]?  // Optional array of image URLs
    
    // Optional fields for exited properties
    public let propertyCost: Double?
    public let date: String?
    public let propertySalesPrice: Double?
    public let salesDate: String?
    public let rentPaid: Double?
    public let totalReturn: Double?
    public let investors: Int?  // For funded_processing status

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case description
        case status
        case objectStatus
        case bedrooms
        case bathrooms
        case area
        case landmark
        case price
        case expFiveYearReturn
        case funded
        case coordinates
        case viewed
        case images
        case propertyCost
        case date
        case propertySalesPrice
        case salesDate
        case rentPaid
        case totalReturn
        case investors
    }
}

// MARK: - Landmark Info
public struct LandmarkInfo: Codable {
    public let name: String
    public let distance: Double

    enum CodingKeys: String, CodingKey {
        case name
        case distance
    }
}

// MARK: - Property Card API to Property Details API Response Conversion
extension PropertyDetailsAPIResponse {
    /// Convert PropertyCardAPI (V1 format) to PropertyDetailsAPIResponse (V2 format)
    /// This is a temporary migration helper to support both API formats
    /// - Parameter v1Item: PropertyCardAPI from V1 response
    /// - Returns: PropertyDetailsAPIResponse with mapped fields and defaults for missing data
    static func fromV1(_ v1Item: PropertyCardAPI) -> PropertyDetailsAPIResponse {
        // Map basic fields
        let id = v1Item.id
        let title = v1Item.title
        let description = "" // V1 doesn't have description in list endpoint
        
        // Map status
        let status = v1Item.status
        
        // Map objectStatus from rented field or status
        let objectStatus: String
        if let rented = v1Item.rented {
            objectStatus = rented ? "rented" : "available"
        } else {
            // Infer from status field
            if status.lowercased().contains("exited") || status.lowercased().contains("sold") {
                objectStatus = "sold"
            } else {
                objectStatus = "rented"
            }
        }
        
        // Map bedrooms and bathrooms
        let bedrooms = v1Item.specs?.bedrooms
        let bathrooms = v1Item.specs?.bathrooms
        
        // Map area (convert sqm to sqft if needed)
        let area: Double
        if let sizeSqFt = v1Item.specs?.sizeSqFt {
            area = sizeSqFt
        } else if let sizeSqm = v1Item.specs?.sizeSqm {
            area = sizeSqm * 10.764 // Convert sqm to sqft
        } else {
            area = 0.0
        }
        
        // Map landmark info (V1 doesn't have this, use defaults)
        let landmark = LandmarkInfo(
            name: v1Item.specs?.area ?? "Dubai",
            distance: 0.0 // V1 doesn't have distance to landmark
        )
        
        // Map price
        let price = v1Item.priceAed ?? 0.0
        
        // Map expected five year return (convert percentage to decimal)
        let expFiveYearReturn: Double
        if let fiveYearReturn = v1Item.metrics?.fiveYearReturn {
            expFiveYearReturn = fiveYearReturn / 100.0 // Convert percentage to decimal
        } else {
            expFiveYearReturn = 0.0
        }
        
        // Map funded percentage (convert from percent to 0.0-1.0)
        let funded = v1Item.funding.percent / 100.0
        
        // Map coordinates - V1 only has center point, create minimal polygon from center
        // For V1, we create a small square around the center point since we don't have polygon data
        let coordinates: [[Double]]
        if let coords = v1Item.specs?.coords {
            // Create a small square polygon around the center point (approximately 10 meters)
            // This allows the polygon to be valid while indicating we don't have exact boundaries
            let lng = coords.lng
            let lat = coords.lat
            let offset = 0.0001 // Approximately 10 meters
            coordinates = [
                [lng - offset, lat - offset], // Bottom-left
                [lng + offset, lat - offset], // Bottom-right
                [lng + offset, lat + offset], // Top-right
                [lng - offset, lat + offset], // Top-left
                [lng - offset, lat - offset]  // Close polygon
            ]
        } else {
            // No coordinates available - use empty array
            // The centerCoordinate computed property will handle this gracefully
            coordinates = []
        }
        
        // Map viewed - V1 doesn't have this, default to false
        let viewed = false
        
        // Map images from V1 media.heroImage
        // V1 has heroImage (single image), convert to array format
        let images: [String]?
        if let heroImage = v1Item.media.heroImage, !heroImage.isEmpty {
            images = [heroImage]
        } else {
            images = nil
        }
        
        // Map optional exited property fields - all nil for V1
        let propertyCost: Double? = nil
        let date: String? = nil
        let propertySalesPrice: Double? = nil
        let salesDate: String? = nil
        let rentPaid: Double? = nil
        let totalReturn: Double? = nil
        
        // Map investors
        let investors = v1Item.funding.investors
        
        return PropertyDetailsAPIResponse(
            id: id,
            title: title,
            description: description,
            status: status,
            objectStatus: objectStatus,
            bedrooms: bedrooms,
            bathrooms: bathrooms,
            area: area,
            landmark: landmark,
            price: price,
            expFiveYearReturn: expFiveYearReturn,
            funded: funded,
            coordinates: coordinates,
            viewed: viewed,
            images: images,
            propertyCost: propertyCost,
            date: date,
            propertySalesPrice: propertySalesPrice,
            salesDate: salesDate,
            rentPaid: rentPaid,
            totalReturn: totalReturn,
            investors: investors
        )
    }
}

// MARK: - Property Details API Response Extensions
extension PropertyDetailsAPIResponse {
    /// Convert coordinates array to CLLocationCoordinate2D array
    /// Coordinates are in format [longitude, latitude]
    public var polygonCoordinates: [CLLocationCoordinate2D] {
        coordinates.map { coord in
            guard coord.count >= 2 else {
                return CLLocationCoordinate2D(latitude: 0, longitude: 0)
            }
            return CLLocationCoordinate2D(latitude: coord[1], longitude: coord[0])
        }
    }
    
    /// Calculate center point of polygon for single-point operations
    public var centerCoordinate: CLLocationCoordinate2D {
        let coords = polygonCoordinates
        guard !coords.isEmpty else {
            return CLLocationCoordinate2D(latitude: 0, longitude: 0)
        }
        let avgLat = coords.map { $0.latitude }.reduce(0, +) / Double(coords.count)
        let avgLng = coords.map { $0.longitude }.reduce(0, +) / Double(coords.count)
        return CLLocationCoordinate2D(latitude: avgLat, longitude: avgLng)
    }
    
    /// Validate that coordinates form a valid polygon (minimum 3 points)
    public var hasValidPolygon: Bool {
        return coordinates.count >= 3
    }
}
