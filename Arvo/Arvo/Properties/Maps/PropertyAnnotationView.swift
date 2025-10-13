//
//  PropertyAnnotationView.swift
//  Arvo
//
//  Created by Farid Shabonov on 28.09.2025.
//

import UIKit
import MapTilerSDK
import DesignSystem

class PropertyAnnotationView: MTCustomAnnotationView {
    
    private let propertyCard: PropertyCardModel
    private let onTap: () -> Void
    
    // UI Components
    private let containerView = UIView()
    private let titleLabel = UILabel()
    private let priceLabel = UILabel()
    private let shapeLayer = CAShapeLayer()
    
    // Design dimensions from SVG
    private var cardWidth: CGFloat = 142 // Will be calculated dynamically
    private let cardHeight: CGFloat = 54
    private let cornerRadius: CGFloat = 6
    private let triangleHeight: CGFloat = 5
    private let triangleWidth: CGFloat = 5
    
    // Padding constants
    private let horizontalPadding: CGFloat = 12
    private let verticalPadding: CGFloat = 8
    
    init(propertyCard: PropertyCardModel, onTap: @escaping () -> Void) {
        self.propertyCard = propertyCard
        self.onTap = onTap
        
        // Calculate required width based on content
        let calculatedWidth = Self.calculateRequiredWidth(for: propertyCard, horizontalPadding: 12)
        // Minimum 142pt, maximum 250pt to prevent overly wide annotations
        self.cardWidth = min(max(142, calculatedWidth), 250)
        
        // Total size includes card + triangle
        let totalHeight = cardHeight + triangleHeight
        let size = CGSize(width: cardWidth, height: totalHeight)
        
        // Position 5 points above property + half height + triangle
        let yOffset = -(totalHeight + 5)
        let offset = MTPoint(x: 0, y: yOffset)
        
        super.init(size: size, coordinates: propertyCard.coordinate, offset: offset)
        
        setupView()
        configureData()
        setupTapGesture()
    }
    
    private static func calculateRequiredWidth(for property: PropertyCardModel, horizontalPadding: CGFloat) -> CGFloat {
        // Create temporary labels to measure text
        let titleLabel = UILabel()
        titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        titleLabel.text = property.title
        titleLabel.numberOfLines = 1
        
        let priceLabel = UILabel()
        priceLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        
        // Format price
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "AED"
        formatter.maximumFractionDigits = 0
        
        if let formattedPrice = formatter.string(from: NSNumber(value: property.price)) {
            priceLabel.text = formattedPrice
        } else {
            priceLabel.text = "AED \(Int(property.price))"
        }
        
        // Measure required sizes
        let titleSize = titleLabel.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: 20))
        let priceSize = priceLabel.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: 20))
        
        // Take the wider of the two + padding
        let maxTextWidth = max(titleSize.width, priceSize.width)
        return maxTextWidth + (horizontalPadding * 2)
    }
    
    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupView() {
        // Create custom shape with rounded rectangle + triangle
        let shapePath = createAnnotationShape()
        
        // Configure shape layer
        shapeLayer.path = shapePath.cgPath
        shapeLayer.fillColor = UIColor.white.cgColor
        shapeLayer.shadowColor = UIColor.black.cgColor
        shapeLayer.shadowOffset = CGSize(width: 0, height: 0)
        shapeLayer.shadowOpacity = 0.25
        shapeLayer.shadowRadius = 6
        
        // Container setup
        containerView.backgroundColor = .clear
        containerView.layer.insertSublayer(shapeLayer, at: 0)
        
        // Title label setup - matching SVG text style
        titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        titleLabel.textColor = UIColor(red: 0x21/255.0, green: 0x27/255.0, blue: 0x2A/255.0, alpha: 1.0)
        titleLabel.numberOfLines = 1
        titleLabel.textAlignment = .left
        titleLabel.lineBreakMode = .byTruncatingTail
        
        // Price label setup - matching SVG text style
        priceLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        priceLabel.textColor = UIColor(red: 0x25/255.0, green: 0x23/255.0, blue: 0x22/255.0, alpha: 1.0)
        priceLabel.textAlignment = .left
        
        // Add subviews
        addSubview(containerView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(priceLabel)
        
        // Setup constraints
        setupConstraints()
    }
    
    private func createAnnotationShape() -> UIBezierPath {
        let path = UIBezierPath()
        
        // Start from top-left corner (after radius)
        path.move(to: CGPoint(x: cornerRadius, y: 0))
        
        // Top edge to top-right corner
        path.addLine(to: CGPoint(x: cardWidth - cornerRadius, y: 0))
        
        // Top-right corner
        path.addArc(
            withCenter: CGPoint(x: cardWidth - cornerRadius, y: cornerRadius),
            radius: cornerRadius,
            startAngle: -.pi / 2,
            endAngle: 0,
            clockwise: true
        )
        
        // Right edge to bottom-right corner
        path.addLine(to: CGPoint(x: cardWidth, y: cardHeight - cornerRadius))
        
        // Bottom-right corner
        path.addArc(
            withCenter: CGPoint(x: cardWidth - cornerRadius, y: cardHeight - cornerRadius),
            radius: cornerRadius,
            startAngle: 0,
            endAngle: .pi / 2,
            clockwise: true
        )
        
        // Bottom edge to triangle start (center - half triangle width)
        let triangleCenterX = cardWidth / 2
        path.addLine(to: CGPoint(x: triangleCenterX + (triangleWidth / 2), y: cardHeight))
        
        // Triangle pointer (pointing down)
        path.addLine(to: CGPoint(x: triangleCenterX, y: cardHeight + triangleHeight))
        path.addLine(to: CGPoint(x: triangleCenterX - (triangleWidth / 2), y: cardHeight))
        
        // Continue bottom edge to bottom-left corner
        path.addLine(to: CGPoint(x: cornerRadius, y: cardHeight))
        
        // Bottom-left corner
        path.addArc(
            withCenter: CGPoint(x: cornerRadius, y: cardHeight - cornerRadius),
            radius: cornerRadius,
            startAngle: .pi / 2,
            endAngle: .pi,
            clockwise: true
        )
        
        // Left edge to top-left corner
        path.addLine(to: CGPoint(x: 0, y: cornerRadius))
        
        // Top-left corner
        path.addArc(
            withCenter: CGPoint(x: cornerRadius, y: cornerRadius),
            radius: cornerRadius,
            startAngle: .pi,
            endAngle: -.pi / 2,
            clockwise: true
        )
        
        path.close()
        return path
    }
    
    private func setupConstraints() {
        containerView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        priceLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let labelSpacing: CGFloat = 2
        
        NSLayoutConstraint.activate([
            // Container constraints - fill entire view
            containerView.topAnchor.constraint(equalTo: topAnchor),
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            // Title label constraints - positioned in card area (not in triangle)
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: verticalPadding),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: horizontalPadding),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -horizontalPadding),
            
            // Price label constraints
            priceLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: labelSpacing),
            priceLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: horizontalPadding),
            priceLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -horizontalPadding),
            priceLabel.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -(triangleHeight + verticalPadding))
        ])
    }
    
    private func configureData() {
        titleLabel.text = propertyCard.title
        
        // Format price with currency
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "AED"
        formatter.maximumFractionDigits = 0
        
        if let formattedPrice = formatter.string(from: NSNumber(value: propertyCard.price)) {
            priceLabel.text = formattedPrice
        } else {
            priceLabel.text = "AED \(Int(propertyCard.price))"
        }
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
        print("🏠 PropertyAnnotationView tapped: \(propertyCard.title)")
        // No animation - just handle the tap
        onTap()
    }
    
    
    // MARK: - Touch Handling
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        // Check if touch is within container bounds
        let containerPoint = convert(point, to: containerView)
        
        if containerView.bounds.contains(containerPoint) {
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
        // Only consider points inside container as "inside"
        let containerPoint = convert(point, to: containerView)
        return containerView.bounds.contains(containerPoint)
    }
    
    
    
    // MARK: - Public Methods
    
    func updateHighlighted(_ highlighted: Bool) {
        CATransaction.begin()
        CATransaction.setAnimationDuration(0.2)
        
        if highlighted {
            shapeLayer.fillColor = UIColor.systemBlue.withAlphaComponent(0.1).cgColor
            shapeLayer.strokeColor = UIColor.systemBlue.cgColor
            shapeLayer.lineWidth = 2
        } else {
            shapeLayer.fillColor = UIColor.white.cgColor
            shapeLayer.strokeColor = nil
            shapeLayer.lineWidth = 0
        }
        
        CATransaction.commit()
    }
    
    func updateForZoomLevel(_ zoomLevel: Double) {
        // Scale annotation based on zoom level for better visibility
        let minScale: CGFloat = 0.4  // Much smaller at zoom out
        let maxScale: CGFloat = 1.0  // Normal size at zoom in
        let minZoom: Double = 5.0    // Lower min zoom
        let maxZoom: Double = 16.0   // Reasonable max zoom
        
        // Calculate scale factor based on zoom level
        let clampedZoom = max(minZoom, min(maxZoom, zoomLevel))
        let normalizedZoom = (clampedZoom - minZoom) / (maxZoom - minZoom)
        let scale = minScale + (maxScale - minScale) * CGFloat(normalizedZoom)
        
        UIView.animate(withDuration: 0.2) {
            self.transform = CGAffineTransform(scaleX: scale, y: scale)
        }
    }
}
