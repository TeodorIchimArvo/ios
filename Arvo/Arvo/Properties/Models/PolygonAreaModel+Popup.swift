//
//  PolygonAreaModel+Popup.swift
//  Arvo
//
//  Created on 2025-01-XX.
//

import DesignSystem
import Foundation

extension PolygonAreaModel {
    /// Converts PolygonAreaModel to MapPropertyDetailPopupModel
    /// Maps polygon area data to the popup format for consistent UI display
    public func toMapPropertyDetailPopupModel() -> MapPropertyDetailPopupModel {
        // Use first tag's iconSvg as primary image if available
        let imageURLStrings: [String] = tags.isEmpty ? [] : [tags[0].iconSvg]
        
        // Format avgRentalReturn as percentage (e.g., 0.3843 -> "38.43%")
        let formattedRentalReturn = String(format: "%.2f", avgRentalReturn * 100) + "%"
        
        // Format expFiveYearReturn as growth percentage with + sign
        let formattedGrowth = "+\(String(format: "%.2f", expFiveYearReturn * 100))"
        
        // Polygon areas don't have bedrooms/bathrooms/area, use N/A or defaults
        // Set bedrooms and bathrooms to 0, area to "Area" to indicate it's a region
        return MapPropertyDetailPopupModel(
            title: title,
            distance: "Area", // Polygon areas don't have distance from landmarks
            bedrooms: 0, // N/A for areas
            bathrooms: 0, // N/A for areas
            area: "Area", // Indicates this is a region, not a specific property
            price: 0, // Polygon areas don't have a single price
            rentalReturn: formattedRentalReturn,
            priceGrowth: formattedGrowth,
            imageURLStrings: imageURLStrings,
            isNew: false,
            status: [], // No status for areas
            investmentStrategy: .balanced // Default strategy
        )
    }
}

