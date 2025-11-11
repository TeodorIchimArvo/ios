//
//  PropertyAnnotationCardView.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 02.11.2025.
//

import SwiftUI
import UIKit

/// UIKit wrapper for PropertyAnnotationCard SwiftUI component
/// Use this for integration with MapTiler or other UIKit-based map frameworks
public class PropertyAnnotationCardView: UIView {

    // MARK: - Properties

    private let hostingController: UIHostingController<PropertyAnnotationCard>
    private let card: PropertyAnnotationCard

    // Store original parameters for updates
    private let imageURL: URL?
    private let title: String
    private let rentalReturn: String
    private let priceGrowth: String
    private let width: CGFloat
    private let showDisclaimer: Bool
    private var isViewed: Bool

    // MARK: - Initialization

    /// Creates a UIKit view wrapping the PropertyAnnotationCard SwiftUI component
    /// - Parameters:
    ///   - imageURL: Property image URL
    ///   - title: Property specs (e.g., "1 Bed | 2 Baths")
    ///   - rentalReturn: Rental return percentage (e.g., "6.44%")
    ///   - priceGrowth: Price growth percentage (e.g., "+12%")
    ///   - width: Card width (defaults to 300pt)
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
        // Store parameters for potential updates
        self.imageURL = imageURL
        self.title = title
        self.rentalReturn = rentalReturn
        self.priceGrowth = priceGrowth
        self.width = width
        self.showDisclaimer = showDisclaimer
        self.isViewed = isViewed

        self.card = PropertyAnnotationCard(
            imageURL: imageURL,
            title: title,
            rentalReturn: rentalReturn,
            priceGrowth: priceGrowth,
            width: width,
            showDisclaimer: showDisclaimer,
            isViewed: isViewed
        )
        self.hostingController = UIHostingController(rootView: card)
        self.hostingController.view.backgroundColor = .clear

        super.init(frame: .zero)

        setupHostingController()
    }

    /// Creates a UIKit view with image URL string
    /// - Parameters:
    ///   - imageURLString: Property image URL as string
    ///   - title: Property specs (e.g., "1 Bed | 2 Baths")
    ///   - rentalReturn: Rental return percentage (e.g., "6.44%")
    ///   - priceGrowth: Price growth percentage (e.g., "+12%")
    ///   - width: Card width (defaults to 300pt)
    ///   - showDisclaimer: Whether to show the disclaimer text and separator (default: false)
    ///   - isViewed: Whether to show the "Viewed" badge in the top-left corner (default: false)
    public convenience init(
        imageURLString: String,
        title: String,
        rentalReturn: String,
        priceGrowth: String,
        width: CGFloat = 300,
        showDisclaimer: Bool = false,
        isViewed: Bool = false
    ) {
        self.init(
            imageURL: URL(string: imageURLString),
            title: title,
            rentalReturn: rentalReturn,
            priceGrowth: priceGrowth,
            width: width,
            showDisclaimer: showDisclaimer,
            isViewed: isViewed
        )
    }

    /// Creates a UIKit view with numeric values
    /// - Parameters:
    ///   - imageURL: Property image URL
    ///   - title: Property specs
    ///   - rentalReturnPercent: Rental return as decimal (e.g., 6.44 for 6.44%)
    ///   - priceGrowthPercent: Price growth as decimal (e.g., 12.0 for +12%)
    ///   - width: Card width (defaults to 300pt)
    ///   - showDisclaimer: Whether to show the disclaimer text and separator (default: false)
    ///   - isViewed: Whether to show the "Viewed" badge in the top-left corner (default: false)
    public convenience init(
        imageURL: URL?,
        title: String,
        rentalReturnPercent: Double,
        priceGrowthPercent: Double,
        width: CGFloat = 300,
        showDisclaimer: Bool = false,
        isViewed: Bool = false
    ) {
        self.init(
            imageURL: imageURL,
            title: title,
            rentalReturn: String(format: "%.2f%%", rentalReturnPercent),
            priceGrowth: priceGrowthPercent >= 0
                ? String(format: "+%.0f%%", priceGrowthPercent)
                : String(format: "%.0f%%", priceGrowthPercent),
            width: width,
            showDisclaimer: showDisclaimer,
            isViewed: isViewed
        )
    }

    /// Creates a UIKit view with image URL string and numeric values
    /// - Parameters:
    ///   - imageURLString: Property image URL as string
    ///   - title: Property specs
    ///   - rentalReturnPercent: Rental return as decimal (e.g., 6.44 for 6.44%)
    ///   - priceGrowthPercent: Price growth as decimal (e.g., 12.0 for +12%)
    ///   - width: Card width (defaults to 300pt)
    ///   - showDisclaimer: Whether to show the disclaimer text and separator (default: false)
    ///   - isViewed: Whether to show the "Viewed" badge in the top-left corner (default: false)
    public convenience init(
        imageURLString: String,
        title: String,
        rentalReturnPercent: Double,
        priceGrowthPercent: Double,
        width: CGFloat = 300,
        showDisclaimer: Bool = false,
        isViewed: Bool = false
    ) {
        self.init(
            imageURL: URL(string: imageURLString),
            title: title,
            rentalReturnPercent: rentalReturnPercent,
            priceGrowthPercent: priceGrowthPercent,
            width: width,
            showDisclaimer: showDisclaimer,
            isViewed: isViewed
        )
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup

    private func setupHostingController() {
        addSubview(hostingController.view)

        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            hostingController.view.topAnchor.constraint(equalTo: topAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: trailingAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])
    }

    // MARK: - Sizing

    /// Returns the size of the annotation card
    public override var intrinsicContentSize: CGSize {
        hostingController.view.intrinsicContentSize
    }

    public override func sizeThatFits(_ size: CGSize) -> CGSize {
        hostingController.sizeThatFits(in: size)
    }

    // MARK: - Update Methods

    /// Update the viewed status of the card
    /// - Parameter isViewed: Whether the property has been viewed
    public func updateViewedStatus(_ isViewed: Bool) {
        // Update stored value
        self.isViewed = isViewed

        // Create a new card with updated viewed status
        let updatedCard = PropertyAnnotationCard(
            imageURL: imageURL,
            title: title,
            rentalReturn: rentalReturn,
            priceGrowth: priceGrowth,
            width: width,
            showDisclaimer: showDisclaimer,
            isViewed: isViewed
        )

        // Update the hosting controller's root view
        hostingController.rootView = updatedCard
    }
}
