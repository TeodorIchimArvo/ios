//
//  PolygonAreaModel.swift
//  Arvo
//
//  Created on 2025-01-XX.
//

import Foundation
import CoreLocation

// MARK: - Polygon Area Rewards
public struct PolygonAreaRewards: Codable {
    public let currencyValueThreshold: Double
    public let pointsGainedAmount: Double
    
    public init(currencyValueThreshold: Double, pointsGainedAmount: Double) {
        self.currencyValueThreshold = currencyValueThreshold
        self.pointsGainedAmount = pointsGainedAmount
    }
}

// MARK: - Polygon Area Tag
public struct PolygonAreaTag: Codable {
    public let title: String
    public let iconSvg: String
    
    public init(title: String, iconSvg: String) {
        self.title = title
        self.iconSvg = iconSvg
    }
}

// MARK: - Polygon Area Model
public struct PolygonAreaModel: Identifiable, Codable {
    public let id: String
    public let title: String
    public let rewards: PolygonAreaRewards
    public let expFiveYearReturn: Double
    public let avgRentalReturn: Double
    public let tags: [PolygonAreaTag]
    public let coordinates: [[Double]] // [[lng, lat], [lng, lat], ...]
    
    public init(
        id: String,
        title: String,
        rewards: PolygonAreaRewards,
        expFiveYearReturn: Double,
        avgRentalReturn: Double,
        tags: [PolygonAreaTag],
        coordinates: [[Double]]
    ) {
        self.id = id
        self.title = title
        self.rewards = rewards
        self.expFiveYearReturn = expFiveYearReturn
        self.avgRentalReturn = avgRentalReturn
        self.tags = tags
        self.coordinates = coordinates
    }
    
    // Convert coordinates to CLLocationCoordinate2D array
    public var coordinatePoints: [CLLocationCoordinate2D] {
        coordinates.compactMap { coord in
            guard coord.count >= 2 else { return nil }
            return CLLocationCoordinate2D(latitude: coord[1], longitude: coord[0])
        }
    }
}

// MARK: - Polygon Area API Response
public struct PolygonAreaAPIResponse: Codable {
    public let data: [PolygonAreaModel]
    
    public init(data: [PolygonAreaModel]) {
        self.data = data
    }
}

