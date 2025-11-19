//
//  Property.swift
//  Networking
//
//  Created by Farid Shabonov on 15.01.2025.
//

import Foundation

/// Property model matching the new database schema
public struct Property: Codable, Identifiable {
    public let id: UUID
    public let createdAt: Date
    public let title: String?
    public let status: PropertyStatus
    public let classification: PropertyClassification?
    public let bedrooms: Int?
    public let sizeSqm: Int?
    public let rented: Bool?
    public let rentAmountMonthlyCents: Int64?
    public let shortDescription: String?
    public let bathrooms: Int?
    public let amountCents: Int64?
    
    public enum CodingKeys: String, CodingKey {
        case id
        case createdAt = "created_at"
        case title
        case status
        case classification
        case bedrooms
        case sizeSqm = "sizeSqm"
        case rented
        case rentAmountMonthlyCents = "rent_amount_monthly_cents"
        case shortDescription = "short_description"
        case bathrooms
        case amountCents = "amount_cents"
    }
}

/// Property Status enum (custom type)
public enum PropertyStatus: String, Codable, CaseIterable {
    case available = "AVAILABLE"
    case funded = "FUNDED"
    case exited = "EXITED"
    case maintenance = "MAINTENANCE"
    case sold = "SOLD"
}

/// Property Classification enum (custom type)
public enum PropertyClassification: String, Codable, CaseIterable {
    case residential = "RESIDENTIAL"
    case commercial = "COMMERCIAL"
    case industrial = "INDUSTRIAL"
    case mixed = "MIXED"
}

/// Property Image model
public struct PropertyImage: Codable, Identifiable {
    public let id: UUID
    public let createdAt: Date
    public let propertyId: UUID
    public let url: String
    
    public enum CodingKeys: String, CodingKey {
        case id
        case createdAt = "created_at"
        case propertyId = "property_id"
        case url
    }
}

/// Property Location model
public struct PropertyLocation: Codable, Identifiable {
    public let id: UUID
    public let createdAt: Date
    public let city: String?
    public let area: String?
    public let mapLat: Decimal?
    public let mapLng: Decimal?
    public let landmark: String?
    public let distanceToLandmarkKm: Decimal?
    public let propertyId: UUID?
    
    public enum CodingKeys: String, CodingKey {
        case id
        case createdAt = "created_at"
        case city
        case area
        case mapLat = "map_lat"
        case mapLng = "map_lng"
        case landmark
        case distanceToLandmarkKm = "distance_to_landmark_km"
        case propertyId = "property_id"
    }
}

/// Property Location Extent model
public struct PropertyLocationExtent: Codable, Identifiable {
    public let id: UUID
    public let createdAt: Date
    public let propertyId: UUID
    public let idx: Int
    public let lat: Decimal
    public let lng: Decimal
    
    public enum CodingKeys: String, CodingKey {
        case id
        case createdAt = "created_at"
        case propertyId = "property_id"
        case idx
        case lat
        case lng
    }
}
