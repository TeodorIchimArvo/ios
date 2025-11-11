//
//  PropertyAnnotationCard.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 02.11.2025.
//

import SwiftUI

/// A property annotation card designed for map markers
/// Displays property image, specs, rental return, and price growth with a pointer triangle
public struct PropertyAnnotationCard: View {

    // MARK: - Properties

    private let imageURL: URL?
    private let title: String
    private let rentalReturn: String
    private let priceGrowth: String
    private let width: CGFloat
    private let showDisclaimer: Bool
    private let isViewed: Bool

    // MARK: - Design Constants (from Figma)

    private let cardHeight: CGFloat = 90
    private let disclaimerSectionHeight: CGFloat = 40
    private let imageSize: CGFloat = 74
    private let imageCornerRadius: CGFloat = 8
    private let cornerRadius: CGFloat = 12
    private let triangleHeight: CGFloat = 8
    private let triangleWidth: CGFloat = 16
    private let horizontalPadding: CGFloat = 12
    private let verticalPadding: CGFloat = 8
    private let imageLeadingPadding: CGFloat = 8
    private let spacing: CGFloat = 12

    // Shadow properties
    private let shadowRadius: CGFloat = 8
    private let shadowOpacity: CGFloat = 0.15
    private let shadowY: CGFloat = 2

    // MARK: - Initialization

    /// Creates a property annotation card
    /// - Parameters:
    ///   - imageURL: Property image URL (remote or local)
    ///   - title: Property specs (e.g., "1 Bed | 2 Baths")
    ///   - rentalReturn: Rental return percentage (e.g., "6.44%")
    ///   - priceGrowth: Price growth percentage (e.g., "+12%")
    ///   - width: Card width (defaults to 300pt, min 280pt, max 400pt)
    ///   - showDisclaimer: Whether to show the disclaimer text and separator (default: false)
    ///   - isViewed: Whether to show the "Viewed" badge in the top-left corner (default: false)
    public init(
        imageURL: URL?,
        title: String,
        rentalReturn: String,
        priceGrowth: String,
        width: CGFloat = 300,
        showDisclaimer: Bool = false,
        isViewed: Bool = false
    ) {
        self.imageURL = imageURL
        self.title = title
        self.rentalReturn = rentalReturn
        self.priceGrowth = priceGrowth
        self.width = min(max(280, width), 400)
        self.showDisclaimer = showDisclaimer
        self.isViewed = isViewed
    }

    /// Creates a property annotation card with image URL string
    /// - Parameters:
    ///   - imageURLString: Property image URL as string
    ///   - title: Property specs (e.g., "1 Bed | 2 Baths")
    ///   - rentalReturn: Rental return percentage (e.g., "6.44%")
    ///   - priceGrowth: Price growth percentage (e.g., "+12%")
    ///   - width: Card width (defaults to 300pt, min 280pt, max 400pt)
    ///   - showDisclaimer: Whether to show the disclaimer text and separator (default: false)
    ///   - isViewed: Whether to show the "Viewed" badge in the top-left corner (default: false)
    public init(
        imageURLString: String,
        title: String,
        rentalReturn: String,
        priceGrowth: String,
        width: CGFloat = 300,
        showDisclaimer: Bool = false,
        isViewed: Bool = false
    ) {
        self.imageURL = URL(string: imageURLString)
        self.title = title
        self.rentalReturn = rentalReturn
        self.priceGrowth = priceGrowth
        self.width = min(max(280, width), 400)
        self.showDisclaimer = showDisclaimer
        self.isViewed = isViewed
    }

    // MARK: - Body

    public var body: some View {
        VStack(spacing: 0) {
            // Card content
            cardContent
                .frame(width: width, height: effectiveCardHeight)
                .background(
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(Color.white)
                        .shadow(
                            color: Color.black.opacity(shadowOpacity),
                            radius: shadowRadius,
                            x: 0,
                            y: shadowY
                        )
                )
                .overlay(alignment: .topLeading) {
                    if isViewed {
                        ViewedStatusView()
                            .padding(EdgeInsets(top: 2, leading: 2, bottom: 0, trailing: 0))
                    }
                }

            // Triangle pointer
            Triangle()
                .fill(Color.white)
                .frame(width: triangleWidth, height: triangleHeight)
                .shadow(
                    color: Color.black.opacity(shadowOpacity),
                    radius: shadowRadius / 2,
                    x: 0,
                    y: shadowY
                )
                .offset(y: -1)
        }
        .frame(width: width, height: effectiveCardHeight + triangleHeight)
    }

    // MARK: - Computed Properties

    /// Calculates the effective card height based on whether disclaimer is shown
    private var effectiveCardHeight: CGFloat {
        showDisclaimer ? cardHeight + disclaimerSectionHeight : cardHeight
    }

    // MARK: - Subviews

    private var cardContent: some View {
        VStack(spacing: 0) {
            // Main content row
            HStack(spacing: spacing) {
                // Property image - async load from URL
                AsyncImage(url: imageURL) { phase in
                    switch phase {
                    case .empty:
                        // Loading placeholder
                        ZStack {
                            Color.gray.opacity(0.1)
                            ProgressView()
                                .tint(Color(.primaryOrange))
                        }
                    case .success(let image):
                        // Successfully loaded image
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    case .failure:
                        // Error placeholder - use default image from main bundle
                        ZStack {
                            Color.gray.opacity(0.1)
                            Image("propertyPlaceholder", bundle: .main)
                                .resizable()
                                .scaledToFit()
                                .foregroundColor(.secondaryGray)
                                .padding(8)
                        }
                    @unknown default:
                        // Fallback
                        Color.gray.opacity(0.1)
                    }
                }
                .frame(width: imageSize, height: imageSize)
                .clipShape(RoundedRectangle(cornerRadius: imageCornerRadius))
                .padding(.leading, imageLeadingPadding)

                // Text content - fills remaining space
                VStack(alignment: .leading, spacing: 8) {
                    // Title (property specs)
                    Text(title)
                        .font(.blinker(size: 14))
                        .foregroundColor(Color.darkGray)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    // Metrics row - distributes evenly
                    HStack(spacing: 12) {
                        // Rental Return
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Rental Return")
                                .font(.blinker(size: 12))
                                .foregroundColor(Color.darkGray)
                                .fixedSize(horizontal: true, vertical: false)

                            Text(rentalReturn)
                                .font(.blinkerBold(size: 20))
                                .foregroundColor(.black)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        // Price Growth
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Price Growth")
                                .font(.blinker(size: 12))
                                .foregroundColor(Color.darkGray)
                                .fixedSize(horizontal: true, vertical: false)

                            Text(priceGrowth)
                                .font(.blinkerBold(size: 20))
                                .foregroundColor(.black)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.trailing, horizontalPadding)
            }
            .padding(.vertical, verticalPadding)

            // Disclaimer section (only shown when flag is true)
            if showDisclaimer {
                VStack(alignment: .center, spacing: 0) {
                    // Separator line
                    Divider()
                        .background(Color.darkGray)
                        .padding(.top, 8)
                        .padding(.horizontal, horizontalPadding)

                    // Disclaimer text
                    Text("Figures are projections, and may change")
                        .font(.blinker(size: 12))
                        .foregroundColor(Color.darkGray)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 8)
                        .padding(.horizontal, horizontalPadding)
                        .padding(.bottom, 8)
                        .multilineTextAlignment(.center)
                }
            }
        }
    }
}

// MARK: - Triangle Shape

/// Custom triangle shape pointing downward
private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()

        // Start from top-left
        path.move(to: CGPoint(x: 0, y: 0))

        // Line to top-right
        path.addLine(to: CGPoint(x: rect.maxX, y: 0))

        // Line to bottom center (point)
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))

        // Close path back to top-left
        path.closeSubpath()

        return path
    }
}

// MARK: - Convenience Initializers

extension PropertyAnnotationCard {

    /// Creates a property annotation card with numeric values
    /// - Parameters:
    ///   - imageURL: Property image URL
    ///   - title: Property specs (e.g., "1 Bed | 2 Baths")
    ///   - rentalReturnPercent: Rental return as decimal (e.g., 6.44 for 6.44%)
    ///   - priceGrowthPercent: Price growth as decimal (e.g., 12.0 for +12%)
    ///   - width: Card width (defaults to 300pt)
    ///   - showDisclaimer: Whether to show the disclaimer text and separator (default: false)
    ///   - isViewed: Whether to show the "Viewed" badge in the top-left corner (default: false)
    public init(
        imageURL: URL?,
        title: String,
        rentalReturnPercent: Double,
        priceGrowthPercent: Double,
        width: CGFloat = 300,
        showDisclaimer: Bool = false,
        isViewed: Bool = false
    ) {
        let rentalReturnFormatted = String(format: "%.2f%%", rentalReturnPercent)
        let priceGrowthFormatted =
            priceGrowthPercent >= 0
            ? String(format: "+%.0f%%", priceGrowthPercent)
            : String(format: "%.0f%%", priceGrowthPercent)

        self.init(
            imageURL: imageURL,
            title: title,
            rentalReturn: rentalReturnFormatted,
            priceGrowth: priceGrowthFormatted,
            width: width,
            showDisclaimer: showDisclaimer,
            isViewed: isViewed
        )
    }

    /// Creates a property annotation card with numeric values and URL string
    /// - Parameters:
    ///   - imageURLString: Property image URL as string
    ///   - title: Property specs (e.g., "1 Bed | 2 Baths")
    ///   - rentalReturnPercent: Rental return as decimal (e.g., 6.44 for 6.44%)
    ///   - priceGrowthPercent: Price growth as decimal (e.g., 12.0 for +12%)
    ///   - width: Card width (defaults to 300pt)
    ///   - showDisclaimer: Whether to show the disclaimer text and separator (default: false)
    ///   - isViewed: Whether to show the "Viewed" badge in the top-left corner (default: false)
    public init(
        imageURLString: String,
        title: String,
        rentalReturnPercent: Double,
        priceGrowthPercent: Double,
        width: CGFloat = 300,
        showDisclaimer: Bool = false,
        isViewed: Bool = false
    ) {
        let rentalReturnFormatted = String(format: "%.2f%%", rentalReturnPercent)
        let priceGrowthFormatted =
            priceGrowthPercent >= 0
            ? String(format: "+%.0f%%", priceGrowthPercent)
            : String(format: "%.0f%%", priceGrowthPercent)

        self.init(
            imageURL: URL(string: imageURLString),
            title: title,
            rentalReturn: rentalReturnFormatted,
            priceGrowth: priceGrowthFormatted,
            width: width,
            showDisclaimer: showDisclaimer,
            isViewed: isViewed
        )
    }
}

// MARK: - Preview Provider

#Preview("Default Annotation") {
    let testURL = URL(
        string: "https://assets.savills.com/properties/UAEGYVI26836S/NBL08742HDR_l_gal.jpg")

    return VStack(spacing: 40) {
        PropertyAnnotationCard(
            imageURL: testURL,
            title: "1 Bed | 2 Baths",
            rentalReturn: "6.44%",
            priceGrowth: "+12%"
        )

        PropertyAnnotationCard(
            imageURL: testURL,
            title: "2 Bed | 3 Baths",
            rentalReturn: "7.25%",
            priceGrowth: "+15%"
        )

        PropertyAnnotationCard(
            imageURL: nil,
            title: "Studio | 1 Bath",
            rentalReturn: "5.80%",
            priceGrowth: "+8%"
        )
    }
    .padding(50)
    .background(Color.gray.opacity(0.1))
}

#Preview("With Numeric Values") {
    let testURLString = "https://assets.savills.com/properties/UAEGYVI26836S/NBL08742HDR_l_gal.jpg"

    return VStack(spacing: 40) {
        PropertyAnnotationCard(
            imageURLString: testURLString,
            title: "Studio",
            rentalReturnPercent: 5.80,
            priceGrowthPercent: 8
        )

        PropertyAnnotationCard(
            imageURLString: testURLString,
            title: "1 Bed | 2 Baths",
            rentalReturnPercent: 6.44,
            priceGrowthPercent: 12
        )

        PropertyAnnotationCard(
            imageURLString: testURLString,
            title: "3 Bed | 4 Baths",
            rentalReturnPercent: 8.95,
            priceGrowthPercent: 22
        )

        PropertyAnnotationCard(
            imageURL: nil,
            title: "Penthouse",
            rentalReturnPercent: 4.20,
            priceGrowthPercent: -3
        )
    }
    .padding(50)
    .background(Color.gray.opacity(0.1))
}

#Preview("Various Widths") {
    let testURL = URL(
        string: "https://assets.savills.com/properties/UAEGYVI26836S/NBL08742HDR_l_gal.jpg")

    return VStack(spacing: 40) {
        ForEach([300, 330, 350, 370, 400], id: \.self) { width in
            PropertyAnnotationCard(
                imageURL: testURL,
                title: "\(width)pt width",
                rentalReturn: "6.44%",
                priceGrowth: "+12%",
                width: CGFloat(width)
            )
        }
    }
    .padding(50)
    .background(Color.gray.opacity(0.1))
}

#Preview("On Map Background") {
    let testURLString = "https://assets.savills.com/properties/UAEGYVI26836S/NBL08742HDR_l_gal.jpg"

    return ZStack {
        // Simulate map background
        LinearGradient(
            colors: [Color.blue.opacity(0.1), Color.green.opacity(0.1)],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()

        VStack(spacing: 80) {
            PropertyAnnotationCard(
                imageURLString: testURLString,
                title: "1 Bed | 2 Baths",
                rentalReturnPercent: 6.44,
                priceGrowthPercent: 12
            )

            PropertyAnnotationCard(
                imageURLString: testURLString,
                title: "2 Bed | 3 Baths",
                rentalReturnPercent: 7.25,
                priceGrowthPercent: 15
            )

            PropertyAnnotationCard(
                imageURL: nil,
                title: "Studio | 1 Bath",
                rentalReturnPercent: 5.80,
                priceGrowthPercent: 8
            )
        }
    }
}

#Preview("With Disclaimer") {
    let testURL = URL(
        string: "https://assets.savills.com/properties/UAEGYVI26836S/NBL08742HDR_l_gal.jpg")

    return VStack(spacing: 40) {
        PropertyAnnotationCard(
            imageURL: testURL,
            title: "1 Bed | 2 Baths",
            rentalReturn: "7.44%",
            priceGrowth: "+14.32%",
            showDisclaimer: true
        )

        PropertyAnnotationCard(
            imageURL: testURL,
            title: "2 Bed | 3 Baths",
            rentalReturn: "7.25%",
            priceGrowth: "+15%",
            showDisclaimer: true
        )
    }
    .padding(50)
    .background(Color.gray.opacity(0.1))
}

#Preview("With Viewed Badge") {
    let testURL = URL(
        string: "https://assets.savills.com/properties/UAEGYVI26836S/NBL08742HDR_l_gal.jpg")

    VStack(spacing: 40) {
        PropertyAnnotationCard(
            imageURL: testURL,
            title: "1 Bed | 2 Baths",
            rentalReturn: "6.44%",
            priceGrowth: "+12%",
            isViewed: true
        )

        PropertyAnnotationCard(
            imageURL: testURL,
            title: "2 Bed | 3 Baths",
            rentalReturn: "7.25%",
            priceGrowth: "+15%",
            isViewed: false
        )

        PropertyAnnotationCard(
            imageURL: testURL,
            title: "Studio | 1 Bath",
            rentalReturn: "5.80%",
            priceGrowth: "+8%",
            showDisclaimer: true,
            isViewed: true
        )
    }
    .padding(50)
    .background(Color.gray.opacity(0.1))
}
