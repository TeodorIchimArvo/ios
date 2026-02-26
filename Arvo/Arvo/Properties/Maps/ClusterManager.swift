//
//  ClusterManager.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.10.2025.
//

import Foundation
import MapTilerSDK
import CoreLocation
import DesignSystem

// MARK: - Cluster Data Model
struct PropertyCluster: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
    let properties: [PropertyCardModel]
    
    var count: Int {
        properties.count
    }
}

// MARK: - Property Cluster Data Source Protocol (DIP - Dependency Inversion)
protocol PropertyClusterDataSource {
    func getProperties() -> [PropertyCardModel]
}

// MARK: - Cluster Manager Protocol (ISP - Interface Segregation)
@MainActor
protocol ClusterManagerProtocol {
    var clusters: [PropertyCluster] { get }
    var clusterAnnotations: [ClusterAnnotationView] { get }
    var individualAnnotations: [PropertyAnnotationView] { get }
    
    func updateClusters(for zoomLevel: Double)
    func removeAllAnnotations()
}

// MARK: - Cluster Manager Implementation (SRP - Single Responsibility)
/// Manages clustering logic for property annotations on the map
/// Responsibility: Determine when to show clusters vs individual annotations based on zoom level
@MainActor
class ClusterManager: ClusterManagerProtocol {
    
    // MARK: - Properties
    private let mapView: MTMapView
    private let dataSource: PropertyClusterDataSource
    
    private(set) var clusters: [PropertyCluster] = []
    private(set) var clusterAnnotations: [ClusterAnnotationView] = []
    private(set) var individualAnnotations: [PropertyAnnotationView] = []
    
    // Zoom thresholds
    private let clusterZoomThreshold: Double = 18.0 // Show clusters below this zoom level
    private let baseClusteringDistance: Double = 0.01 // Base distance threshold for clustering at high zoom (in degrees)
    
    // Callback for annotation taps
    var onPropertyTapped: ((PropertyCardModel) -> Void)?
    var onClusterTapped: ((PropertyCluster) -> Void)?
    
    private var currentZoomLevel: Double = 10.0
    
    // MARK: - Initialization
    init(mapView: MTMapView, dataSource: PropertyClusterDataSource) {
        self.mapView = mapView
        self.dataSource = dataSource
    }
    
    // MARK: - Public Methods
    
    /// Update clusters based on zoom level
    /// - Parameter zoomLevel: Current map zoom level
    func updateClusters(for zoomLevel: Double) {
        currentZoomLevel = zoomLevel
        
        print("📍 ClusterManager: updateClusters called with zoom: \(zoomLevel)")
        print("📍 Clustering threshold: \(clusterZoomThreshold)")
        print("📍 Current annotations: \(clusterAnnotations.count) clusters, \(individualAnnotations.count) individual")
        
        // Remove all existing annotations first (critical to prevent duplicates)
        removeAllAnnotations()
        
        // Decide whether to show clusters or individual annotations
        // Note: showClusters() and showIndividualAnnotations() are async and handle their own Task creation
        if shouldShowClusters(at: zoomLevel) {
            print("📍 Showing CLUSTERS (zoom < \(clusterZoomThreshold))")
            showClusters()
        } else {
            print("📍 Showing INDIVIDUAL properties (zoom >= \(clusterZoomThreshold))")
            showIndividualAnnotations()
        }
    }
    
    /// Remove all annotations from the map
    func removeAllAnnotations() {
        print("🗑️ ClusterManager.removeAllAnnotations: Removing \(clusterAnnotations.count) cluster annotations and \(individualAnnotations.count) individual annotations")
        
        // Remove cluster annotations
        for annotation in clusterAnnotations {
            annotation.remove()
        }
        clusterAnnotations.removeAll()
        
        // Remove individual annotations
        for annotation in individualAnnotations {
            annotation.remove()
        }
        individualAnnotations.removeAll()
        
        print("🗑️ ClusterManager.removeAllAnnotations: Cleanup complete")
    }
    
    // MARK: - Private Methods
    
    /// Determine if clusters should be shown at the given zoom level
    private func shouldShowClusters(at zoomLevel: Double) -> Bool {
        zoomLevel < clusterZoomThreshold
    }
    
    /// Show clustered annotations
    private func showClusters() {
        let properties = dataSource.getProperties()
        
        print("📍 showClusters: Processing \(properties.count) properties at zoom \(currentZoomLevel)")
        
        // Cluster properties based on distance
        let clusteredProperties = clusterProperties(properties)
        self.clusters = clusteredProperties
        
        print("📍 Created \(clusteredProperties.count) clusters")
        
        // Create cluster annotations
        Task {
            var newClusterAnnotations: [ClusterAnnotationView] = []
            var newIndividualAnnotations: [PropertyAnnotationView] = []
            
            for cluster in clusteredProperties {
                if cluster.count > 1 {
                    // Multiple properties - show as cluster badge
                    print("📍 Creating cluster annotation with \(cluster.count) properties at \(cluster.coordinate)")
                    let annotation = ClusterAnnotationView(
                        clusterSize: cluster.count,
                        coordinate: cluster.coordinate,
                        onTap: {  },
                        onDoubleTap: { [weak self] in
                            // Double tap: zoom to reveal all properties
                            self?.handleClusterDoubleTap(cluster)
                        }
                    )
                    
                    annotation.updateForZoomLevel(currentZoomLevel)
                    await annotation.addTo(mapView)
                    newClusterAnnotations.append(annotation)
                } else if let property = cluster.properties.first {
                    // Single property - ALWAYS show as individual property annotation
                    // This provides better UX by showing the actual property card instead of a "1" badge
                    print("📍 Creating individual annotation for single-property cluster: \(property.title)")
                    let annotation = await createIndividualAnnotation(for: property)
                    annotation.updateForZoomLevel(currentZoomLevel)
                    await annotation.addTo(mapView)
                    newIndividualAnnotations.append(annotation)
                }
            }
            
            print("📍 Added \(newClusterAnnotations.count) cluster annotations and \(newIndividualAnnotations.count) individual annotations")
            self.clusterAnnotations = newClusterAnnotations
            self.individualAnnotations = newIndividualAnnotations
        }
    }
    
    /// Show individual property annotations
    private func showIndividualAnnotations() {
        let properties = dataSource.getProperties()
        
        print("📍 showIndividualAnnotations: Processing \(properties.count) properties")
        
        Task {
            var newAnnotations: [PropertyAnnotationView] = []
            
            for property in properties {
                print("📍 Creating individual annotation for: \(property.title)")
                let annotation = await createIndividualAnnotation(for: property)
                annotation.updateForZoomLevel(currentZoomLevel)
                await annotation.addTo(mapView)
                newAnnotations.append(annotation)
            }
            
            print("📍 Added \(newAnnotations.count) individual annotations")
            self.individualAnnotations = newAnnotations
        }
    }
    
    /// Create individual property annotation
    private func createIndividualAnnotation(for property: PropertyCardModel) async -> PropertyAnnotationView {
        return PropertyAnnotationView(propertyCard: property) { [weak self] in
            // Verify ID is still valid before passing
            guard UUID(uuidString: property.id.uuidString) != nil else {
                return
            }
            
            self?.onPropertyTapped?(property)
        }
    }
    
    /// Get clustering distance based on current zoom level
    /// Lower zoom = larger distance (more aggressive clustering)
    private func getClusteringDistance() -> Double {
        // Calculate zoom-aware clustering distance
        // At zoom 5 (far out), use much larger distance
        // At zoom 12 (close in), use base distance
        
        let minZoom = 5.0
        let maxZoom = 12.0
        
        // Clamp zoom level
        let clampedZoom = max(minZoom, min(maxZoom, currentZoomLevel))
        
        // Calculate scale factor (inverse: lower zoom = higher multiplier)
        // At zoom 5: multiplier = 10.0
        // At zoom 12: multiplier = 1.0
        let zoomRange = maxZoom - minZoom
        let zoomProgress = (clampedZoom - minZoom) / zoomRange
        let multiplier = 10.0 - (9.0 * zoomProgress) // 10.0 at zoom 5, 1.0 at zoom 12
        
        let distance = baseClusteringDistance * multiplier
        
        print("📍 Clustering distance at zoom \(currentZoomLevel): \(distance) (multiplier: \(multiplier))")
        
        return distance
    }
    
    /// Cluster properties based on zoom-aware distance
    private func clusterProperties(_ properties: [PropertyCardModel]) -> [PropertyCluster] {
        guard !properties.isEmpty else { return [] }
        
        // Get zoom-aware clustering distance
        let clusteringDistance = getClusteringDistance()
        
        var remainingProperties = properties
        var clusters: [PropertyCluster] = []
        
        while !remainingProperties.isEmpty {
            // Take the first property as cluster center
            let centerProperty = remainingProperties.removeFirst()
            var clusterProperties = [centerProperty]
            
            // Find nearby properties
            var i = 0
            while i < remainingProperties.count {
                let property = remainingProperties[i]
                let distance = calculateDistance(
                    from: centerProperty.coordinate,
                    to: property.coordinate
                )
                
                if distance < clusteringDistance {
                    clusterProperties.append(property)
                    remainingProperties.remove(at: i)
                } else {
                    i += 1
                }
            }
            
            // Calculate cluster center
            let clusterCenter = calculateClusterCenter(clusterProperties)
            
            // Create cluster
            let cluster = PropertyCluster(
                coordinate: clusterCenter,
                properties: clusterProperties
            )
            clusters.append(cluster)
        }
        
        // Second pass: merge clusters that are too close together
        return mergeClustersIfNeeded(clusters, distance: clusteringDistance)
    }
    
    /// Merge clusters that are too close together
    /// This prevents visual overlap of cluster badges
    private func mergeClustersIfNeeded(_ clusters: [PropertyCluster], distance: Double) -> [PropertyCluster] {
        guard clusters.count > 1 else { return clusters }
        
        // Calculate merge threshold based on zoom level
        // At very low zoom (5-7), be much more aggressive with merging
        let mergeMultiplier: Double
        if currentZoomLevel < 7.0 {
            mergeMultiplier = 3.0 // Very aggressive at low zoom
        } else if currentZoomLevel < 9.0 {
            mergeMultiplier = 2.5 // Aggressive at medium-low zoom
        } else if currentZoomLevel < 11.0 {
            mergeMultiplier = 2.0 // Moderate at medium zoom
        } else {
            mergeMultiplier = 1.5 // Conservative at high zoom
        }
        
        print("📍 Merge multiplier at zoom \(currentZoomLevel): \(mergeMultiplier)x")
        
        var mergedClusters: [PropertyCluster] = []
        var remainingClusters = clusters
        
        // Keep merging until no more merges are possible (iterative approach)
        var didMerge = true
        var iterationCount = 0
        
        while didMerge && iterationCount < 10 { // Max 10 iterations to prevent infinite loops
            didMerge = false
            iterationCount += 1
            
            var tempMerged: [PropertyCluster] = []
            var tempRemaining = remainingClusters
            
            while !tempRemaining.isEmpty {
                let mainCluster = tempRemaining.removeFirst()
                var combinedProperties = mainCluster.properties
                var merged = false
                
                // Find clusters to merge
                var i = 0
                while i < tempRemaining.count {
                    let otherCluster = tempRemaining[i]
                    let clusterDistance = calculateDistance(
                        from: mainCluster.coordinate,
                        to: otherCluster.coordinate
                    )
                    
                    // Merge if clusters are close (use zoom-aware threshold)
                    if clusterDistance < distance * mergeMultiplier {
                        combinedProperties.append(contentsOf: otherCluster.properties)
                        tempRemaining.remove(at: i)
                        didMerge = true
                        merged = true
                    } else {
                        i += 1
                    }
                }
                
                // Create merged cluster
                let mergedCenter = calculateClusterCenter(combinedProperties)
                let mergedCluster = PropertyCluster(
                    coordinate: mergedCenter,
                    properties: combinedProperties
                )
                tempMerged.append(mergedCluster)
            }
            
            remainingClusters = tempMerged
        }
        
        mergedClusters = remainingClusters
        
        if mergedClusters.count < clusters.count {
            print("📍 Merged \(clusters.count) clusters into \(mergedClusters.count) clusters (took \(iterationCount) iteration(s))")
        }
        
        return mergedClusters
    }
    
    /// Calculate the center coordinate of a cluster
    private func calculateClusterCenter(_ properties: [PropertyCardModel]) -> CLLocationCoordinate2D {
        guard !properties.isEmpty else {
            return CLLocationCoordinate2D(latitude: 0, longitude: 0)
        }
        
        let avgLat = properties.map { $0.coordinate.latitude }.reduce(0, +) / Double(properties.count)
        let avgLon = properties.map { $0.coordinate.longitude }.reduce(0, +) / Double(properties.count)
        
        return CLLocationCoordinate2D(latitude: avgLat, longitude: avgLon)
    }
    
    /// Calculate distance between two coordinates
    private func calculateDistance(from coord1: CLLocationCoordinate2D, to coord2: CLLocationCoordinate2D) -> Double {
        let latDiff = coord1.latitude - coord2.latitude
        let lonDiff = coord1.longitude - coord2.longitude
        return sqrt(latDiff * latDiff + lonDiff * lonDiff)
    }
    
    /// Handle cluster tap - zoom in by 2 levels
    private func handleClusterTap(_ cluster: PropertyCluster) {
        print("🔍 Cluster tapped: Zooming in by 2 levels to center: \(cluster.coordinate)")
        // Notify delegate
        onClusterTapped?(cluster)
        
        // Zoom in to cluster location by 2 levels
        Task {
            let newZoom = currentZoomLevel + 2.0 // Zoom in by 2 levels
            print("🔍 Setting zoom from \(currentZoomLevel) to \(newZoom) centered on cluster")
            
            // First set the center to the cluster coordinate
            await mapView.easeTo(
                cluster.coordinate,
                options: .init(center: cluster.coordinate, zoom: newZoom),
                animationOptions: .init(shouldAnimate: true)
            )
        }
    }
    
    /// Handle cluster double tap - zoom until properties are revealed
    private func handleClusterDoubleTap(_ cluster: PropertyCluster) {
        print("🔍🔍 Cluster double-tapped: Zooming to reveal properties at center: \(cluster.coordinate)")
        // Notify delegate
        onClusterTapped?(cluster)
        
        // Zoom directly to the threshold where individual properties are shown
        Task {
            // Calculate target zoom: MORE than threshold to ensure properties are clearly visible
            // Adding 1.0 instead of 0.5 for better visibility
            let targetZoom = clusterZoomThreshold + 1.0  // 13.0 instead of 12.5
            
            print("🔍 Current zoom: \(currentZoomLevel), Target zoom: \(targetZoom), centering on cluster")
            
            // First set the center to the cluster coordinate (animated)
            await mapView.easeTo(
                cluster.coordinate,
                options: .init(center: cluster.coordinate, zoom: targetZoom),
                animationOptions: .init(shouldAnimate: true)
            )
            
            print("🔍 Camera set to zoom \(targetZoom) - properties should now be visible")
        }
    }
    
    // MARK: - Public Helper Methods
    
    /// Get cluster threshold for external configuration
    func getClusterThreshold() -> Double {
        return clusterZoomThreshold
    }
    
    /// Update individual annotation for zoom level
    func updateAnnotationsForZoom(_ zoomLevel: Double) {
        currentZoomLevel = zoomLevel
        
        // Update cluster annotations
        for annotation in clusterAnnotations {
            annotation.updateForZoomLevel(zoomLevel)
        }
        
        // Update individual annotations
        for annotation in individualAnnotations {
            annotation.updateForZoomLevel(zoomLevel)
        }
    }
}

// MARK: - Default Data Source Implementation
/// Default implementation of PropertyClusterDataSource
class DefaultPropertyDataSource: PropertyClusterDataSource {
    private var properties: [PropertyCardModel]

    init(properties: [PropertyCardModel]) {
        self.properties = properties
    }

    func getProperties() -> [PropertyCardModel] {
        return properties
    }

    /// Update the properties in the data source
    func updateProperties(_ newProperties: [PropertyCardModel]) {
        self.properties = newProperties
    }
}

