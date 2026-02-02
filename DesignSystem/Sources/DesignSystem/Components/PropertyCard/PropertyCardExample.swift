//
//  PropertyCardExample.swift
//  DesignSystem
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI

#if DEBUG
// MARK: - Property Card Example
struct PropertyCardExample: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Example 1: Capital Appreciation Strategy
                PropertyCard(
                    model: PropertyCardModel.mockedFifthProperty,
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
                    model: PropertyCardModel.mockedSecondProperty,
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
                    model: PropertyCardModel.mockedThirdProperty,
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
                    model: PropertyCardModel.mockedForthProperty,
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
#endif
