//
//  ClusterAnnotationView.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.10.2025.
//

import UIKit
import MapTilerSDK
import DesignSystem
import MapKit
import SwiftUI

/// Custom annotation view for displaying property clusters on the map
class ClusterAnnotationView: MTCustomAnnotationView {
    
    // MARK: - Properties
    private let clusterSize: Int
    private let onTap: () -> Void
    private let onDoubleTap: (() -> Void)?
    
    // UI Components
    private let containerView = UIView()
    private let countLabel = UILabel()
    private let iconImageView = UIImageView()
    
    // MARK: - Initialization
    init(clusterSize: Int, coordinate: CLLocationCoordinate2D, onTap: @escaping () -> Void, onDoubleTap: (() -> Void)? = nil) {
        self.clusterSize = clusterSize
        self.onTap = onTap
        self.onDoubleTap = onDoubleTap
        
        // Calculate size based on cluster count
        let viewSize = ClusterAnnotationView.calculateSize(for: clusterSize)
        let offset = MTPoint(x: 0, y: -viewSize.height / 2)
        
        super.init(size: viewSize, coordinates: coordinate, offset: offset)
        
        setupView()
        configureData()
        setupTapGesture()
    }
    
    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Private Methods
    
    private func setupView() {
        // Container setup with circular shape
        containerView.layer.cornerRadius = bounds.width / 2
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerView.layer.shadowOpacity = 0.25
        containerView.layer.shadowRadius = 4
        containerView.layer.borderWidth = 3
        containerView.layer.borderColor = UIColor.white.cgColor
        
        // Set background color based on cluster size
        containerView.backgroundColor = getColorForClusterSize(clusterSize)
        
        // Count label setup
        countLabel.font = UIFont.systemFont(ofSize: getFontSize(for: clusterSize), weight: .bold)
        countLabel.textColor = .white
        countLabel.textAlignment = .center
        
        // Icon setup (house icon for properties)
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.tintColor = .white
        iconImageView.image = Image.mapPropertyIcon.convertImageToUIImage()
        
        // Add subviews
        addSubview(containerView)
        containerView.addSubview(countLabel)
        containerView.addSubview(iconImageView)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        containerView.translatesAutoresizingMaskIntoConstraints = false
        countLabel.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // Container constraints
            containerView.topAnchor.constraint(equalTo: topAnchor),
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor),
            containerView.widthAnchor.constraint(equalTo: containerView.heightAnchor),
            
            // Icon constraints (top)
            iconImageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 8),
            iconImageView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 16),
            iconImageView.heightAnchor.constraint(equalToConstant: 16),
            
            // Count label constraints (below icon)
            countLabel.topAnchor.constraint(equalTo: iconImageView.bottomAnchor, constant: 2),
            countLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 4),
            countLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -4),
            countLabel.bottomAnchor.constraint(lessThanOrEqualTo: containerView.bottomAnchor, constant: -8)
        ])
    }
    
    private func configureData() {
        countLabel.text = formatClusterCount(clusterSize)
    }
    
    private func setupTapGesture() {
        // Single tap gesture
        let singleTapGesture = UITapGestureRecognizer(target: self, action: #selector(handleSingleTap))
        singleTapGesture.numberOfTapsRequired = 1
        addGestureRecognizer(singleTapGesture)
        
        // Double tap gesture (if provided)
        if onDoubleTap != nil {
            let doubleTapGesture = UITapGestureRecognizer(target: self, action: #selector(handleDoubleTap))
            doubleTapGesture.numberOfTapsRequired = 2
            addGestureRecognizer(doubleTapGesture)
            
            // Single tap should wait for double tap to fail
            singleTapGesture.require(toFail: doubleTapGesture)
        }
        
        isUserInteractionEnabled = true
    }
    
    @objc private func handleSingleTap() {
        print("👆 Single tap on cluster with \(clusterSize) properties")
        // Animate tap feedback
        UIView.animate(withDuration: 0.1, animations: {
            self.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.transform = .identity
            }
        }
        
        onTap()
    }
    
    @objc private func handleDoubleTap() {
        print("👆👆 Double tap on cluster with \(clusterSize) properties")
        // Animate double tap feedback (more pronounced)
        UIView.animate(withDuration: 0.15, animations: {
            self.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
        }) { _ in
            UIView.animate(withDuration: 0.15) {
                self.transform = .identity
            }
        }
        
        onDoubleTap?()
    }
    
    // MARK: - Helper Methods
    
    /// Calculate size based on cluster count
    private static func calculateSize(for count: Int) -> CGSize {
        switch count {
        case 0...9:
            return CGSize(width: 50, height: 50)
        case 10...99:
            return CGSize(width: 60, height: 60)
        case 100...999:
            return CGSize(width: 70, height: 70)
        default:
            return CGSize(width: 80, height: 80)
        }
    }
    
    /// Get color based on cluster size (more properties = darker/more prominent color)
    private func getColorForClusterSize(_ count: Int) -> UIColor {
        // Use PrimaryOrange (#EE4F00) for all clusters with varying opacity
        let baseColor = UIColor(Color.primaryOrange)
        
        switch count {
        case 0...5:
            return baseColor.withAlphaComponent(0.8)
        case 6...10:
            return baseColor.withAlphaComponent(0.85)
        case 11...20:
            return baseColor.withAlphaComponent(0.9)
        default:
            return baseColor.withAlphaComponent(0.95)
        }
    }
    
    /// Get font size based on cluster count
    private func getFontSize(for count: Int) -> CGFloat {
        switch count {
        case 0...9:
            return 16
        case 10...99:
            return 18
        case 100...999:
            return 20
        default:
            return 22
        }
    }
    
    /// Format cluster count for display
    private func formatClusterCount(_ count: Int) -> String {
        if count >= 1000 {
            return String(format: "%.1fk", Double(count) / 1000.0)
        }
        return "\(count)"
    }
    
    // MARK: - Public Methods
    
    func updateForZoomLevel(_ zoomLevel: Double) {
        // Scale cluster based on zoom level
        let minScale: CGFloat = 0.6
        let maxScale: CGFloat = 1.0
        let minZoom: Double = 5.0
        let maxZoom: Double = 16.0
        
        let clampedZoom = max(minZoom, min(maxZoom, zoomLevel))
        let normalizedZoom = (clampedZoom - minZoom) / (maxZoom - minZoom)
        let scale = minScale + (maxScale - minScale) * CGFloat(normalizedZoom)
        
        UIView.animate(withDuration: 0.2) {
            self.transform = CGAffineTransform(scaleX: scale, y: scale)
        }
    }
    
    // MARK: - Touch Handling
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let containerPoint = convert(point, to: containerView)
        
        if containerView.bounds.contains(containerPoint) {
            // Check if this is a multi-touch gesture (pinch/zoom)
            if let touches = event?.allTouches, touches.count > 1 {
                return nil
            }
            return self
        }
        return nil
    }
    
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        let containerPoint = convert(point, to: containerView)
        return containerView.bounds.contains(containerPoint)
    }
}

