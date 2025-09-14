//
//  PropertyCardExample.swift
//  DesignSystem
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI

// MARK: - Property Card Example
struct PropertyCardExample: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Example 1: Capital Appreciation Strategy
                PropertyCard(
                    model: PropertyCardModel(
                        id: "1",
                        title: "1BR Apartment, Tower A, Downtown",
                        specifications: "1 Bed | Rented | 1,001 Sq Ft.",
                        location: "Dubai",
                        price: "AED 1,168,000",
                        netRentalYield: "6.44%",
                        capitalAppreciation: "9.86%",
                        fiveYearReturn: "48.51%",
                        fundingPercentage: 69.0,
                        fundingStatusText: "funded",
                        likesCount: 153,
                        imageNames: ["property-preview-1", "property-preview-2"],
                        investmentStrategy: .capitalAppreciation,
                        distanceFromBurjKhalifa: "1.45 km away from Burj Khalifa"
                    ),
                    action: PropertyCardAction(
                        onCardTapped: {
                            print("Capital Appreciation property tapped")
                        },
                        onLikeTapped: {
                            print("Like button tapped for Capital Appreciation property")
                        }
                    )
                )
                
                // Example 2: Balanced Strategy
                PropertyCard(
                    model: PropertyCardModel(
                        id: "2",
                        title: "1BR Apartment, Tower A, Downtown",
                        specifications: "1 Bed | Rented | 1,001 Sq Ft.",
                        location: "Dubai",
                        price: "AED 1,168,000",
                        netRentalYield: "6.44%",
                        capitalAppreciation: "9.86%",
                        fiveYearReturn: "48.51%",
                        fundingPercentage: 69.0,
                        fundingStatusText: "funded",
                        likesCount: 153,
                        imageNames: ["property-preview-2"],
                        investmentStrategy: .balanced,
                        distanceFromBurjKhalifa: "1.45 km away from Burj Khalifa"
                    ),
                    action: PropertyCardAction(
                        onCardTapped: {
                            print("Balanced property tapped")
                        },
                        onLikeTapped: {
                            print("Like button tapped for Balanced property")
                        }
                    )
                )
                
                // Example 3: High Yield Strategy
                PropertyCard(
                    model: PropertyCardModel(
                        id: "3",
                        title: "1BR Apartment, Tower A, Downtown",
                        specifications: "1 Bed | Rented | 1,001 Sq Ft.",
                        location: "Dubai",
                        price: "AED 1,168,000",
                        netRentalYield: "6.44%",
                        capitalAppreciation: "9.86%",
                        fiveYearReturn: "48.51%",
                        fundingPercentage: 69.0,
                        fundingStatusText: "funded",
                        likesCount: 153,
                        imageNames: ["property-preview-3", "property-preview-1", "property-preview-2"],
                        investmentStrategy: .highYield,
                        distanceFromBurjKhalifa: "1.45 km away from Burj Khalifa"
                    ),
                    action: PropertyCardAction(
                        onCardTapped: {
                            print("High Yield property tapped")
                        },
                        onLikeTapped: {
                            print("Like button tapped for High Yield property")
                        }
                    )
                )
                
                // Example 4: Different Property with Different Metrics
                PropertyCard(
                    model: PropertyCardModel(
                        id: "4",
                        title: "2BR Villa, Marina District",
                        specifications: "2 Bed | Available | 1,500 Sq Ft.",
                        location: "Dubai",
                        price: "AED 2,500,000",
                        netRentalYield: "8.2%",
                        capitalAppreciation: "12.5%",
                        fiveYearReturn: "65.3%",
                        fundingPercentage: 45.0,
                        fundingStatusText: "funded",
                        likesCount: 89,
                        imageNames: ["property-preview-1"],
                        investmentStrategy: .highYield,
                        distanceFromBurjKhalifa: "3.2 km away from Burj Khalifa"
                    ),
                    action: PropertyCardAction(
                        onCardTapped: {
                            print("Marina Villa tapped")
                        },
                        onLikeTapped: {
                            print("Like button tapped for Marina Villa")
                        }
                    )
                )
            }
            .padding()
        }
        .background(Color.sand5)
    }
}

// MARK: - Preview
struct PropertyCardExample_Previews: PreviewProvider {
    static var previews: some View {
        PropertyCardExample()
            .previewLayout(.sizeThatFits)
    }
}
