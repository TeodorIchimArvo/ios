//
//  PropertyAnnotationView.swift
//  Arvo
//
//  Created by AI Assistant on 28.09.2025.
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
    
    
    init(propertyCard: PropertyCardModel, onTap: @escaping () -> Void) {
        self.propertyCard = propertyCard
        self.onTap = onTap
        
        let size = CGSize(width: 200, height: 80)
        let offset = MTPoint(x: 0, y: -40) // Offset to position above the property
        
        super.init(size: size, coordinates: propertyCard.coordinate, offset: offset)
        
        setupView()
        configureData()
        setupTapGesture()
    }
    
    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupView() {
        // Container setup
        containerView.backgroundColor = .white
        containerView.layer.cornerRadius = 12
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerView.layer.shadowOpacity = 0.15
        containerView.layer.shadowRadius = 8
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = UIColor.systemGray5.cgColor
        
        // Title label setup
        titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        titleLabel.textColor = UIColor.label
        titleLabel.numberOfLines = 2
        titleLabel.textAlignment = .left
        
        // Price label setup
        priceLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        priceLabel.textColor = UIColor.label
        priceLabel.textAlignment = .left
        
        // Add subviews
        addSubview(containerView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(priceLabel)
        
        // Setup constraints
        setupConstraints()
    }
    
    private func setupConstraints() {
        containerView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        priceLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // Container constraints
            containerView.topAnchor.constraint(equalTo: topAnchor),
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            // Title label constraints
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            
            // Price label constraints
            priceLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            priceLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 12),
            priceLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -12),
            priceLabel.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -12)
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
        UIView.animate(withDuration: 0.2) {
            if highlighted {
                self.containerView.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.1)
                self.containerView.layer.borderColor = UIColor.systemBlue.cgColor
                self.containerView.layer.borderWidth = 2
            } else {
                self.containerView.backgroundColor = .white
                self.containerView.layer.borderColor = UIColor.systemGray5.cgColor
                self.containerView.layer.borderWidth = 1
            }
        }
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
