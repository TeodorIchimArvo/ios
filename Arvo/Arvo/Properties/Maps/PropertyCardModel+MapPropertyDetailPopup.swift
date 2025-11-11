//
//  PropertyCardModel+MapPropertyDetailPopup.swift
//  Arvo
//
//  Created by Farid Shabonov on 09.11.2025.
//

import DesignSystem
import Foundation

extension PropertyCardModel {
    /// Converts PropertyCardModel to MapPropertyDetailPopupModel
    /// Handles edge cases with default values for missing data
    public func toMapPropertyDetailPopupModel() -> MapPropertyDetailPopupModel {
        // Parse bedrooms and bathrooms from specifications string
        // Format is typically "X Bed | Status | Y Sq Ft." or "X Bed | Y Bath | Z Sq Ft."
        let (bedrooms, bathrooms, area) = parseSpecifications(specifications)

        // Convert imageNames to URLs
        // For now, use a placeholder URL structure or empty array
        let imageURLStrings: [String] =
            imageNames.isEmpty
            ? []
            : imageNames.map { (name: String) -> String in
                // If it's already a URL, use it; otherwise construct a placeholder
                if name.hasPrefix("http://") || name.hasPrefix("https://") {
                    return name
                } else {
                    // Use a test URL for now - replace with actual image URL logic when available
                    return
                        "https://assets.savills.com/properties/UAEGYVI26836S/NBL08742HDR_l_gal.jpg"
                }
            }

        // Determine property status based on funding status
        // Default to available if funding percentage is less than 100%
        // Use DesignSystem.PropertyStatus explicitly to avoid type conflict
        let status: [DesignSystem.PropertyStatus] =
            fundingPercentage < 100.0
            ? [DesignSystem.PropertyStatus.available]
            : [DesignSystem.PropertyStatus.vacant]

        // Use distance from Burj Khalifa, or default if empty
        let distance =
            distanceFromBurjKhalifa.isEmpty
            ? "Distance not available"
            : distanceFromBurjKhalifa

        // Format capital appreciation to ensure it has a + sign if positive
        let formattedPriceGrowth =
            capitalAppreciation.hasPrefix("+") || capitalAppreciation.hasPrefix("-")
            ? capitalAppreciation
            : "+\(capitalAppreciation)"

        return MapPropertyDetailPopupModel(
            title: title,
            distance: distance,
            bedrooms: bedrooms,
            bathrooms: bathrooms,
            area: area,
            price: price,
            rentalReturn: netRentalYield,
            priceGrowth: formattedPriceGrowth,
            imageURLStrings: imageURLStrings,
            isNew: false,  // Can be enhanced later if PropertyCardModel includes this field
            status: status,
            investmentStrategy: investmentStrategy
        )
    }

    /// Parses specifications string to extract bedrooms, bathrooms, and area
    /// Handles various formats: "X Bed | Status | Y Sq Ft.", "Studio | Status | Y Sq Ft.", or "X Bed | Y Bath | Z Sq Ft."
    private func parseSpecifications(_ specs: String) -> (
        bedrooms: Int, bathrooms: Int, area: String
    ) {
        let components = specs.components(separatedBy: "|").map {
            $0.trimmingCharacters(in: .whitespaces)
        }

        var bedrooms = 0
        var bathrooms = 1  // Default to 1 bathroom if not specified
        var area = "Area not available"

        for component in components {
            let lowercased = component.lowercased()

            // Check for "Studio" (0 bedrooms)
            if lowercased.contains("studio") {
                bedrooms = 0
                bathrooms = 1  // Studios typically have 1 bathroom
                continue
            }

            // Check for bedrooms (e.g., "3 Bed", "3 Bedrooms", "1BR")
            if lowercased.contains("bed") || lowercased.contains("br") {
                let numbers = component.components(separatedBy: CharacterSet.decimalDigits.inverted)
                    .joined()
                if let bedCount = Int(numbers) {
                    bedrooms = bedCount
                }
            }

            // Check for bathrooms (e.g., "1 Bath", "2 Bathrooms", "1BA")
            if lowercased.contains("bath") || lowercased.contains("ba") {
                let numbers = component.components(separatedBy: CharacterSet.decimalDigits.inverted)
                    .joined()
                if let bathCount = Int(numbers) {
                    bathrooms = bathCount
                }
            }

            // Check for area (e.g., "1,002 sq. ft.", "1002 Sq Ft")
            if lowercased.contains("sq") || lowercased.contains("ft") {
                area = component
            }
        }

        return (bedrooms, bathrooms, area)
    }
}
