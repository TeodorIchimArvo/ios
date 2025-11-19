//
//  PropertyAnnotationView.swift
//  Arvo
//
//  Created by Farid Shabonov on 28.09.2025.
//  Refactored to use PropertyAnnotationCardView from DesignSystem
//

import DesignSystem
import MapTilerSDK
import UIKit

class PropertyAnnotationView: MTCustomAnnotationView {

    private let propertyCard: PropertyCardModel
    private let onTap: () -> Void

    // UI Components - Using DesignSystem component
    private let cardView: PropertyAnnotationCardView

    // Design dimensions from DesignSystem
    private let cardWidth: CGFloat = 300
    private let cardHeight: CGFloat = 90
    private let triangleHeight: CGFloat = 8

    // Store current scale for offset calculations
    private var currentScale: CGFloat = 1.0

    init(propertyCard: PropertyCardModel, onTap: @escaping () -> Void) {
        self.propertyCard = propertyCard
        self.onTap = onTap

        // Get first property image URL from API
        // Validate URL before using - PropertyAnnotationCardView accepts optional URL
        let imageURL: URL?
        if let firstURLString = propertyCard.imageURLs.first,
           !firstURLString.isEmpty {
            imageURL = URL(string: firstURLString)
        } else {
            imageURL = nil
        }

        // Check if property has been viewed
        let isViewed = ViewedPropertiesManager.shared.isViewed(propertyId: propertyCard.id)

        // Create DesignSystem card view
        // PropertyAnnotationCardView handles nil URL by showing placeholder
        self.cardView = PropertyAnnotationCardView(
            imageURL: imageURL,
            title: propertyCard.specifications,
            rentalReturn: propertyCard.netRentalYield,
            priceGrowth: propertyCard.capitalAppreciation,
            width: cardWidth,
            isViewed: isViewed
        )

        // Total size includes card + triangle
        let totalHeight = cardHeight + triangleHeight
        let size = CGSize(width: cardWidth, height: totalHeight)

        // Center the annotation horizontally and position triangle tip at coordinate
        // The offset is from the coordinate to the annotation's center point
        let offset = MTPoint(x: 0, y: -totalHeight / 2)

        super.init(size: size, coordinates: propertyCard.coordinate, offset: offset)

        setupView()
        setupTapGesture()
    }

    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupView() {
        // Add DesignSystem card view
        addSubview(cardView)

        // Setup constraints
        cardView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: topAnchor),
            cardView.leadingAnchor.constraint(equalTo: leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: trailingAnchor),
            cardView.bottomAnchor.constraint(equalTo: bottomAnchor),
        ])

        cardView.isUserInteractionEnabled = true
    }

    private func setupTapGesture() {
        // Set up tap gesture recognizer
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        tapGesture.numberOfTapsRequired = 1
        tapGesture.numberOfTouchesRequired = 1
        tapGesture.cancelsTouchesInView = false
        tapGesture.delaysTouchesBegan = false
        tapGesture.delaysTouchesEnded = false

        // Add only tap gesture - let pinch pass through via hit testing
        addGestureRecognizer(tapGesture)

        isUserInteractionEnabled = true
    }

    @objc private func handleTap() {
        // Verify ID is valid before calling onTap
        guard UUID(uuidString: propertyCard.id.uuidString) != nil else {
            return
        }
        
        onTap()
    }

    // MARK: - Touch Handling

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        // Check if touch is within card bounds
        let cardPoint = convert(point, to: cardView)

        if cardView.bounds.contains(cardPoint) {
            // Check if this is a multi-touch gesture (pinch/zoom)
            if let touches = event?.allTouches, touches.count > 1 {
                // Multi-touch gesture - let it pass through to map
                return nil
            }

            // Single touch on annotation - handle tap
            return self
        } else {
            // Outside annotation - let map handle it
            return nil
        }
    }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        // Only consider points inside card as "inside"
        let cardPoint = convert(point, to: cardView)
        return cardView.bounds.contains(cardPoint)
    }

    // MARK: - Public Methods

    func updateHighlighted(_ highlighted: Bool) {
        UIView.animate(withDuration: 0.2) {
            if highlighted {
                // Scale up slightly and reduce opacity for highlight effect
                self.cardView.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
                self.cardView.alpha = 0.9
            } else {
                // Return to normal
                self.cardView.transform = .identity
                self.cardView.alpha = 1.0
            }
        }
    }

    func updateForZoomLevel(_ zoomLevel: Double) {
        // Scale annotation based on zoom level for better visibility
        let minScale: CGFloat = 0.4  // Much smaller at zoom out
        let maxScale: CGFloat = 1.0  // Normal size at zoom in
        let minZoom: Double = 5.0  // Lower min zoom
        let maxZoom: Double = 16.0  // Reasonable max zoom

        // Calculate scale factor based on zoom level
        let clampedZoom = max(minZoom, min(maxZoom, zoomLevel))
        let normalizedZoom = (clampedZoom - minZoom) / (maxZoom - minZoom)
        let scale = minScale + (maxScale - minScale) * CGFloat(normalizedZoom)

        // Store current scale for later use
        currentScale = scale

        // Scale from bottom center (where triangle tip is) to keep it anchored to coordinate
        // When scaling from center, the bottom moves up by (height/2) * (1 - scale)
        // We compensate by translating down after scaling
        let totalHeight = cardHeight + triangleHeight
        let translateY = (totalHeight / 2) * (1.0 - scale)

        UIView.animate(withDuration: 0.2) {
            // Apply scale first, then translate down to keep bottom anchored
            let scaleTransform = CGAffineTransform(scaleX: scale, y: scale)
            let translateTransform = CGAffineTransform(translationX: 0, y: translateY)
            self.transform = scaleTransform.concatenating(translateTransform)
        }
    }

    /// Update the viewed status of the annotation card
    /// This should be called when returning to the map to refresh the badge visibility
    func updateViewedStatus() {
        // Check current viewed status
        let isViewed = ViewedPropertiesManager.shared.isViewed(propertyId: propertyCard.id)

        // Update the card view with new viewed status
        cardView.updateViewedStatus(isViewed)
    }
}
