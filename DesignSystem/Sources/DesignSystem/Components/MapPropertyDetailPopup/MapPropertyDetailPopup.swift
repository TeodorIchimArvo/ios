//
//  MapPropertyDetailPopup.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 09.11.2025.
//

import SwiftUI

/// A popup component displaying detailed property information for map interactions
///
/// This component shows comprehensive property details including image, price, location,
/// specifications, and investment metrics. Designed to appear when users interact with
/// property markers on a map.
///
/// Example usage:
/// ```swift
/// MapPropertyDetailPopup(
///     model: propertyModel,
///     onViewDetails: { print("View details tapped") },
///     onClose: { isPresented = false }
/// )
/// ```
public struct MapPropertyDetailPopup: View {
    // MARK: - Properties

    private let model: MapPropertyDetailPopupModel
    private let onViewDetailsAction: () -> Void
    private let bottomPadding: CGFloat
    private let showViewPropertyButton: Bool

    // MARK: - Design Constants

    private let containerPadding: CGFloat = 16
    private let cornerRadius: CGFloat = 12
    private let verticalSpacing: CGFloat = 16
    private let horizontalSpacing: CGFloat = 16
    private let topSectionSpacing: CGFloat = 8
    private let priceSectionTopSpacing: CGFloat = 20
    private let shadowRadius: CGFloat = 8
    private let shadowOpacity: CGFloat = 0.08
    private let borderWidth: CGFloat = 1
    private let borderColor: Color = .borderLightGray

    // MARK: - Initialization

    /// Creates a property detail popup
    /// - Parameters:
    ///   - model: Property information to display
    ///   - bottomPadding: Bottom padding for the popup (default: 40pt). Use 180pt for main map, 40pt for detail map.
    ///   - showViewPropertyButton: Whether to show the "View Property" button (default: true). Set to false when viewing the same property.
    ///   - onViewDetails: Action triggered when "View Property" button is tapped
    public init(
        model: MapPropertyDetailPopupModel,
        bottomPadding: CGFloat = 40,
        showViewPropertyButton: Bool = true,
        onViewDetails: @escaping () -> Void = {}
    ) {
        self.model = model
        self.bottomPadding = bottomPadding
        self.showViewPropertyButton = showViewPropertyButton
        self.onViewDetailsAction = onViewDetails
    }

    // MARK: - Body

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Top section: Image and status tags
            HStack(alignment: .top, spacing: horizontalSpacing) {
                PropertyImageSection(
                    imageURL: model.primaryImage(),
                    investmentStrategy: model.investmentStrategy()
                )

                if !model.status().isEmpty {
                    VStack(alignment: .leading, spacing: topSectionSpacing) {
                        PropertyStatusTagsSection(status: model.status())
                        PropertyDistanceTagSection(distance: model.distance())
                    }
                } else {
                    PropertyDistanceTagSection(distance: model.distance())
                }

                Spacer()
            }
            .padding(.bottom, verticalSpacing)

            // Property title
            PropertyInfoSection(title: model.title())
                .padding(.bottom, verticalSpacing)

            // Specifications grid
            PropertySpecificationsSection(
                bedrooms: model.bedrooms(),
                bathrooms: model.bathrooms(),
                area: model.area()
            )
            .padding(.bottom, verticalSpacing)

            // Metrics grid
            PropertyMetricsSection(
                rentalReturn: model.rentalYield(),
                priceGrowth: model.growth()
            )
            .padding(.bottom, priceSectionTopSpacing)

            // Price section with button
            PropertyPriceSection(
                price: model.price(),
                onViewProperty: onViewDetailsAction,
                showButton: showViewPropertyButton
            )
        }
        .padding(containerPadding)
        .background(Color.white)
        .cornerRadius(cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(borderColor, lineWidth: borderWidth)
        )
        .shadow(
            color: Color.black.opacity(shadowOpacity),
            radius: shadowRadius,
            x: 0,
            y: 2
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Property details card")
    }
}

// MARK: - Preview Provider

#Preview("Default Property") {
    ZStack {
        Color.gray.opacity(0.1)
            .ignoresSafeArea()

        MapPropertyDetailPopup(
            model: .mock(),
            onViewDetails: { print("View property tapped") }
        )
        .padding(20)
    }
}

#Preview("Without New Badge") {
    ZStack {
        Color.gray.opacity(0.1)
            .ignoresSafeArea()

        MapPropertyDetailPopup(
            model: .mockWithoutBadge(),
            onViewDetails: { print("View property tapped") }
        )
        .padding(20)
    }
}

#Preview("Multiple Properties") {
    ScrollView {
        VStack(spacing: 24) {
            MapPropertyDetailPopup(
                model: .mock(),
                onViewDetails: {}
            )

            MapPropertyDetailPopup(
                model: .mockWithoutBadge(),
                onViewDetails: {}
            )

            MapPropertyDetailPopup(
                model: MapPropertyDetailPopupModel(
                    title: "Studio Apartment, Marina Heights",
                    distance: "20 km Away From Downtown",
                    bedrooms: 1,
                    bathrooms: 1,
                    area: "450 sq. ft.",
                    price: 750_000,
                    rentalReturn: "7.20%",
                    priceGrowth: "+8.50",
                    imageURLStrings: [],
                    isNew: false,
                    status: [.available],
                    investmentStrategy: .balanced
                ),
                onViewDetails: {}
            )
        }
        .padding(20)
    }
    .background(Color.gray.opacity(0.1))
}

#Preview("On Map Background") {
    ZStack {
        LinearGradient(
            colors: [
                Color.blue.opacity(0.2),
                Color.green.opacity(0.2),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()

        VStack {
            Spacer()

            MapPropertyDetailPopup(
                model: .mock(),
                onViewDetails: { print("View property") }
            )
            .padding(20)
        }
    }
}

#Preview("With 180pt Bottom Padding (Main Map)") {
    ZStack {
        Color.gray.opacity(0.1)
            .ignoresSafeArea()

        VStack {
            Spacer()

            MapPropertyDetailPopup(
                model: .mock(),
                bottomPadding: 180,
                onViewDetails: { print("View property tapped") }
            )
            .padding(.horizontal, 20)
            .padding(.bottom, 180)
        }
    }
}

#Preview("With 40pt Bottom Padding (Detail Map)") {
    ZStack {
        Color.gray.opacity(0.1)
            .ignoresSafeArea()

        VStack {
            Spacer()

            MapPropertyDetailPopup(
                model: .mock(),
                bottomPadding: 40,
                onViewDetails: { print("View property tapped") }
            )
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
    }
}

#Preview("Capital Appreciation Strategy") {
    ZStack {
        Color.gray.opacity(0.1)
            .ignoresSafeArea()

        MapPropertyDetailPopup(
            model: MapPropertyDetailPopupModel(
                title: "Growth Property",
                distance: "2 km Away From Burj Khalifa",
                bedrooms: 2,
                bathrooms: 2,
                area: "1,200 sq. ft.",
                price: 1_500_000,
                rentalReturn: "5.50%",
                priceGrowth: "+18.00",
                imageURLStrings: [
                    "https://assets.savills.com/properties/UAEGYVI26836S/NBL08742HDR_l_gal.jpg"
                ],
                investmentStrategy: .capitalAppreciation
            ),
            onViewDetails: {}
        )
        .padding(20)
    }
}

#Preview("High Yield Strategy") {
    ZStack {
        Color.gray.opacity(0.1)
            .ignoresSafeArea()

        MapPropertyDetailPopup(
            model: MapPropertyDetailPopupModel(
                title: "Income Property",
                distance: "5 km Away From Downtown",
                bedrooms: 3,
                bathrooms: 2,
                area: "1,500 sq. ft.",
                price: 2_200_000,
                rentalReturn: "8.50%",
                priceGrowth: "+6.00",
                imageURLStrings: [
                    "https://assets.savills.com/properties/UAEGYVI26836S/NBL08742HDR_l_gal.jpg"
                ],
                investmentStrategy: .highYield
            ),
            onViewDetails: {}
        )
        .padding(20)
    }
}

#Preview("Balanced Strategy") {
    ZStack {
        Color.gray.opacity(0.1)
            .ignoresSafeArea()

        MapPropertyDetailPopup(
            model: MapPropertyDetailPopupModel(
                title: "Balanced Property",
                distance: "3 km Away From Marina",
                bedrooms: 2,
                bathrooms: 2,
                area: "1,100 sq. ft.",
                price: 1_800_000,
                rentalReturn: "7.00%",
                priceGrowth: "+10.00",
                imageURLStrings: [
                    "https://assets.savills.com/properties/UAEGYVI26836S/NBL08742HDR_l_gal.jpg"
                ],
                investmentStrategy: .balanced
            ),
            onViewDetails: {}
        )
        .padding(20)
    }
}
