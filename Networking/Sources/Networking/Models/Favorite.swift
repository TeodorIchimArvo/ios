//
//  Favorite.swift
//  Networking
//
//  Created by Farid Shabonov on 15.01.2025.
//

import Foundation

/// Favorite model matching the new database schema
public struct Favorite: Codable, Identifiable {
    public let userId: UUID
    public let propertyId: UUID
    public let createdAt: Date
    
    public var id: String { "\(userId.uuidString)-\(propertyId.uuidString)" }
    
    public enum CodingKeys: String, CodingKey {
        case userId = "user_id"
        case propertyId = "property_id"
        case createdAt = "created_at"
    }
    
    public init(userId: UUID, propertyId: UUID, createdAt: Date) {
        self.userId = userId
        self.propertyId = propertyId
        self.createdAt = createdAt
    }
}
