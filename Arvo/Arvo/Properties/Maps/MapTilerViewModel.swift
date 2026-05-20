//
//  MapTilerViewModel.swift
//  Arvo
//
//  Created by Farid Shabonov on 17.09.2025.
//

import CoreLocation
import DesignSystem
import Foundation
import MapTilerSDK
import Networking
import SwiftUI

// MARK: - MapTilerViewModel Protocol
@MainActor
protocol MapTilerViewModelProtocol: ObservableObject {
    var mapView: MTMapView { get }
    var properties: [PropertyCardModel] { get set }
    var mapItems: [MTMarker] { get set }
    var customAnnotations: [PropertyAnnotationView] { get set }
    var isLoading: Bool { get }
    var errorMessage: String? { get set }
    var isClusteringEnabled: Bool { get set }
    var onAnnotationTapped: ((PropertyCardModel) -> Void)? { get set }
    var showPopupOnAnnotationTap: Bool { get set }

    func loadProperties()
    func resetCamera()
    func selectPropertyAtCoordinate(_ coordinate: CLLocationCoordinate2D) async
    func findClosestProperty(to coordinate: CLLocationCoordinate2D) async -> PropertyCardModel?
    func addMarkers()
    func removeAllMarkers()
    func updateFilteredProperties(_ filteredProperties: [PropertyCardModel])
}

// MARK: - MapTilerViewModel Implementation
@MainActor
class MapTilerViewModel: MapTilerViewModelProtocol {
    // MARK: - Published Properties
    @Published var properties: [PropertyCardModel] = []
    @Published var mapItems: [MTMarker] = []
    @Published var customAnnotations: [PropertyAnnotationView] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isClusteringEnabled: Bool = true  // Clustering enabled by default
    @Published var showPopupOnAnnotationTap: Bool = false  // Default: direct navigation

    // Popup state management
    @Published var selectedPropertyForPopup: PropertyCardModel?
    @Published var isPopupPresented: Bool = false
    
    // Polygon area state management
    @Published var polygonAreas: [PolygonAreaModel] = []
    @Published var selectedPolygonAreaForPopup: PolygonAreaModel?
    @Published var isPolygonAreaPopupPresented: Bool = false

    // MARK: - Private Properties
    private(set) var mapView: MTMapView
    private let defaultCenter = CLLocationCoordinate2D(latitude: 25.1972, longitude: 55.2744)  // Burj Khalifa
    private let defaultZoom: Double = 10.0
    private let densityRadius: Double = 0.02  // ~2.2 km at 25°N, used for finding densest property cluster

    // Cluster manager for handling clustering logic (OCP - Open/Closed Principle)
    // Internal so subclasses can access
    var clusterManager: ClusterManager?
    var dataSource: DefaultPropertyDataSource?

    // Callback for annotation taps
    var onAnnotationTapped: ((PropertyCardModel) -> Void)?

    // Current zoom level for annotation scaling
    @Published var currentZoomLevel: Double = 10.0

    // Track if markers are being added to prevent duplicates
    private var isAddingMarkers: Bool = false

    // MARK: - Initialization
    init() {
        // Configure MapTiler SDK
        MapTilerConfig.configure()

        // Create map options
        let options = MTMapOptions(
            center: defaultCenter,
            zoom: defaultZoom
        )

        // Initialize map view with building layer enabled
        let initialFrame = CGRect(x: 0, y: 0, width: 375, height: 400)
        self.mapView = MTMapView(
            frame: initialFrame,
            options: options,
            referenceStyle: .custom(
                URL(
                    string:
                        "https://api.maptiler.com/maps/01997116-2e88-7000-9841-29e360371dbe/style.json?key=AcilJw4VawrGoLFti3DD"
                )!)
        )
    }

    deinit {
        // Clean up callbacks to prevent retain cycles
        onAnnotationTapped = nil

        // Clean up cluster manager callbacks on MainActor
        // Since ClusterManager is @MainActor, we need to access it on MainActor
        if let clusterManager = clusterManager {
            MainActor.assumeIsolated {
                clusterManager.onPropertyTapped = nil
                clusterManager.onClusterTapped = nil
            }
        }

        // Clean up building resources when view model is deallocated
        // Capture mapView strongly to avoid accessing self during deallocation
        // Use Task.detached to ensure it doesn't capture self
        let mapViewToCleanup = mapView
        Task.detached { @MainActor in
            await MapTilerManager.shared.cleanupResources(mapViewToCleanup)
        }
    }

    // MARK: - Public Methods

    /// Load properties from data source
    func loadProperties() {
        isLoading = true
        errorMessage = nil

        Task {
            do {
                // Use V2 API contract
                let response = try await PropertiesService.shared.fetchPropertiesListV2()
                let loadedProperties = response.data.compactMap { PropertyCardModel(from: $0) }

                await MainActor.run {
                    self.properties = loadedProperties
                    self.isLoading = false

                    print("🚀 Loaded \(loadedProperties.count) properties from API")
                    print("🚀 Clustering enabled: \(self.isClusteringEnabled)")

                    // Initialize cluster manager with data source
                    self.dataSource = DefaultPropertyDataSource(properties: loadedProperties)
                    if let dataSource = self.dataSource {
                        self.clusterManager = ClusterManager(
                            mapView: self.mapView, dataSource: dataSource)

                        // Wire up property tap to call the viewModel's callback (which will be set by the view)
                        self.clusterManager?.onPropertyTapped = { [weak self] property in
                            // Verify ID is valid before forwarding
                            guard UUID(uuidString: property.id.uuidString) != nil else {
                                return
                            }

                            self?.onAnnotationTapped?(property)
                        }

                        self.clusterManager?.onClusterTapped = { [weak self] cluster in
                            // Cluster tap will automatically zoom in (handled by ClusterManager)
                            print("Cluster tapped with \(cluster.count) properties")
                        }
                        print("🚀 ClusterManager initialized successfully")
                    } else {
                        print("⚠️ Failed to initialize ClusterManager - dataSource is nil")
                    }
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                    print("❌ Failed to load properties: \(error.localizedDescription)")
                }
                return
            }

            // IMPORTANT: Add markers AFTER cluster manager is initialized
            // Must happen after MainActor.run completes
            await MainActor.run {
                print("🚀 Now calling addMarkers()")
            }
            addMarkers()

            // Wait for map style to be fully loaded before adding building polygons
            await waitForStyleLoaded()
            await MapTilerManager.shared.addBuildingPolygonsToMap(mapView)
            
            // Load and add polygon areas
            await loadPolygonAreas()
        }
    }

    /// Wait for map style to be fully loaded with timeout
    private func waitForStyleLoaded() async {
        let maxAttempts = 20
        let delayMs: UInt64 = 100_000_000  // 100ms

        for attempt in 1...maxAttempts {
            if mapView.style != nil {
                print("✅ Main map style loaded after \(attempt) attempts")
                return
            }
            print("⏳ Waiting for main map style... (attempt \(attempt)/\(maxAttempts))")
            try? await Task.sleep(nanoseconds: delayMs)
        }

        print("⚠️ Main map style not loaded after \(maxAttempts) attempts")
    }

    /// Reset camera to focus on the densest concentration of properties
    func resetCamera() {
        Task {
            guard !properties.isEmpty else {
                await mapView.easeTo(
                    defaultCenter,
                    options: MTCameraOptions(zoom: defaultZoom),
                    animationOptions: MTAnimationOptions(shouldAnimate: true)
                )
                return
            }

            let concentratedProperties = findDensestGroup(of: properties, radius: densityRadius)
            let bounds = calculateBoundingBox(of: concentratedProperties)
            let center = CLLocationCoordinate2D(
                latitude: (bounds.minLatitude + bounds.maxLatitude) / 2.0,
                longitude: (bounds.minLongitude + bounds.maxLongitude) / 2.0
            )
            let fittedZoom = calculateZoomToFit(bounds: bounds, viewSize: mapView.frame.size, padding: 60.0)

            // Ensure zoom is at or above the cluster threshold so properties
            // appear as individual annotations, not cluster badges
            let annotationMinZoom = clusterManager?.getClusterThreshold() ?? 18.0
            let zoom = max(fittedZoom, annotationMinZoom)

            await mapView.easeTo(
                center,
                options: MTCameraOptions(zoom: zoom),
                animationOptions: MTAnimationOptions(shouldAnimate: true)
            )
        }
    }

    /// Update properties displayed on the map based on filtered results
    /// Call this when filters change to sync the map with the property list
    func updateFilteredProperties(_ filteredProperties: [PropertyCardModel]) {
        // Update internal properties array
        self.properties = filteredProperties

        // Initialize or update the data source and cluster manager
        if let existingDataSource = dataSource {
            // Update existing data source
            existingDataSource.updateProperties(filteredProperties)
        } else {
            // First time - initialize data source and cluster manager
            self.dataSource = DefaultPropertyDataSource(properties: filteredProperties)
            if let newDataSource = self.dataSource {
                self.clusterManager = ClusterManager(mapView: self.mapView, dataSource: newDataSource)

                // Wire up property tap callback
                self.clusterManager?.onPropertyTapped = { [weak self] property in
                    guard UUID(uuidString: property.id.uuidString) != nil else { return }
                    self?.onAnnotationTapped?(property)
                }

                self.clusterManager?.onClusterTapped = { cluster in
                    print("Cluster tapped with \(cluster.count) properties")
                }
                print("🗺️ ClusterManager initialized with \(filteredProperties.count) filtered properties")
            }
        }

        // Refresh the markers on the map
        removeAllMarkers()
        addMarkers()

        // Load polygon areas and building overlays on first update
        if polygonAreas.isEmpty {
            Task {
                await waitForStyleLoaded()
                await MapTilerManager.shared.addBuildingPolygonsToMap(mapView)
                await loadPolygonAreas()
            }
        }

        print("🗺️ Map updated with \(filteredProperties.count) filtered properties")
    }

    /// Select property at a given coordinate (for marker tap handling)
    func selectPropertyAtCoordinate(_ coordinate: CLLocationCoordinate2D) async {
        // Find the property closest to the tapped coordinate
        let _ = await findClosestProperty(to: coordinate)
        // This method is now handled by the view layer for navigation
        // The actual navigation is done in MapTilesView
    }

    /// Add markers for all properties
    func addMarkers() {
        Task {
            await addMarkersToMap()
        }
    }

    /// Remove all markers from map
    func removeAllMarkers() {
        Task {
            // Remove cluster manager annotations if enabled
            if isClusteringEnabled, let clusterManager = clusterManager {
                clusterManager.removeAllAnnotations()
            }

            // Remove all markers
            for marker in mapItems {
                await mapView.removeMarker(marker)
            }

            // Remove all custom annotations
            for annotation in customAnnotations {
                annotation.remove()
            }

            await MainActor.run {
                self.mapItems.removeAll()
                self.customAnnotations.removeAll()
            }
        }
    }

    /// Clean up all building resources (for manual cleanup if needed)
    func cleanupBuildingResources() {
        Task {
            await MapTilerManager.shared.removeBuildingPolygonsFromMap(mapView)
        }
    }

    /// Refresh viewed status for all annotations
    /// Call this when returning to the map to update badge visibility
    func refreshAnnotationViewedStatus() {
        if isClusteringEnabled, let clusterManager = clusterManager {
            // Refresh individual annotations in cluster manager
            for annotation in clusterManager.individualAnnotations {
                annotation.updateViewedStatus()
            }
        } else {
            // Refresh annotations in legacy mode
            for annotation in customAnnotations {
                annotation.updateViewedStatus()
            }
        }
    }

    /// Update annotations for zoom level changes
    func updateAnnotationsForZoom(_ zoomLevel: Double) {
        // Use cluster manager if enabled
        if isClusteringEnabled, let clusterManager = clusterManager {
            // Check if zoom level crossed the clustering threshold
            let threshold = clusterManager.getClusterThreshold()
            let previouslyShowingClusters = currentZoomLevel < threshold
            let nowShowingClusters = zoomLevel < threshold

            // Check if zoom changed significantly within cluster mode
            // This triggers re-clustering to merge/split clusters based on new zoom-aware distance
            let zoomChangedSignificantly = abs(zoomLevel - currentZoomLevel) > 0.5
            let inClusterMode = nowShowingClusters

            // Update current zoom level AFTER checking the previous state
            currentZoomLevel = zoomLevel

            // If state changed (cluster <-> individual), update clusters
            if previouslyShowingClusters != nowShowingClusters {
                print("🔄 Zoom threshold crossed: \(currentZoomLevel) - Updating clusters")
                clusterManager.updateClusters(for: zoomLevel)
            } else if inClusterMode && zoomChangedSignificantly {
                // Re-cluster when zoom changes significantly within cluster mode
                // This ensures clusters merge/split based on zoom-aware distance
                print(
                    "🔄 Significant zoom change in cluster mode: \(currentZoomLevel) - Re-clustering"
                )
                clusterManager.updateClusters(for: zoomLevel)
            } else {
                // Just update scaling (minor zoom changes)
                clusterManager.updateAnnotationsForZoom(zoomLevel)
            }
        } else {
            // Update current zoom level
            currentZoomLevel = zoomLevel

            // Update all annotations with new zoom level (legacy behavior)
            for annotation in customAnnotations {
                annotation.updateForZoomLevel(zoomLevel)
            }
        }
    }

    /// Add markers to the map view
    private func addMarkersToMap() async {
        // Prevent concurrent calls that could cause duplicates
        guard !isAddingMarkers else {
            print("⚠️ addMarkersToMap: Already in progress, skipping duplicate call")
            return
        }

        isAddingMarkers = true
        defer { isAddingMarkers = false }

        // Clear existing markers and annotations first
        for marker in mapItems {
            await mapView.removeMarker(marker)
        }

        for annotation in customAnnotations {
            annotation.remove()
        }

        // Clear cluster manager annotations if enabled (must happen before creating new ones)
        if isClusteringEnabled, let clusterManager = clusterManager {
            clusterManager.removeAllAnnotations()
        }

        // Get current zoom level
        let currentZoom = await mapView.getZoom()

        print("🗺️ addMarkersToMap: Current zoom: \(currentZoom)")
        print("🗺️ Clustering enabled: \(isClusteringEnabled)")
        print("🗺️ ClusterManager exists: \(clusterManager != nil)")

        // Use cluster manager if enabled
        if isClusteringEnabled, let clusterManager = clusterManager {
            print("🗺️ Using ClusterManager to display annotations")

            // Ensure cluster manager is fully cleaned up before adding new annotations
            // Wait a bit to ensure removal is complete
            try? await Task.sleep(nanoseconds: 100_000_000)  // 100ms

            // Let cluster manager handle annotation display based on zoom
            clusterManager.updateClusters(for: currentZoom)

            // Clear local annotations since cluster manager handles them
            await MainActor.run {
                self.customAnnotations.removeAll()
                self.mapItems.removeAll()
            }
        } else {
            // Legacy behavior - show all annotations
            // Create new custom annotations
            var newAnnotations: [PropertyAnnotationView] = []

            for property in properties {
                // Create custom annotation view
                let annotation = PropertyAnnotationView(propertyCard: property) { [weak self] in
                    // Handle annotation tap
                    self?.onAnnotationTapped?(property)
                }

                // Set initial scale based on current zoom level
                annotation.updateForZoomLevel(currentZoom)

                // Add annotation to map
                await annotation.addTo(mapView)
                newAnnotations.append(annotation)
            }

            // Update annotations on main actor
            await MainActor.run {
                self.customAnnotations = newAnnotations
                self.mapItems.removeAll()  // Clear markers since we're using annotations now
            }
        }

        // Center the map on the annotations after they're added
        if !properties.isEmpty {
            await centerMapOnProperties()
        }
    }

    /// Center the map on all properties to ensure markers are visible
    private func centerMapOnProperties() async {
        guard !properties.isEmpty else { return }

        // Calculate the center point of all properties
        let avgLatitude =
            properties.map { $0.coordinate.latitude }.reduce(0, +) / Double(properties.count)
        let avgLongitude =
            properties.map { $0.coordinate.longitude }.reduce(0, +) / Double(properties.count)
        let center = CLLocationCoordinate2D(latitude: avgLatitude, longitude: avgLongitude)

        // Create fly to options and center the map
        let options = MTFlyToOptions()
        await mapView.flyTo(center, options: options, animationOptions: nil)
    }

    /// Find the property closest to a given coordinate
    func findClosestProperty(to coordinate: CLLocationCoordinate2D) async -> PropertyCardModel? {
        guard
            !properties.isEmpty,
            let geoJSONBuilding = await MapTilerManager.shared.findBuildingInGeoJSON(at: coordinate)
        else {
            return nil
        }

        // ONLY check if tap is within any GeoJSON building polygon
        return findClosestPropertyToBuilding(geoJSONBuilding)
    }

    /// Find the closest property to a building
    private func findClosestPropertyToBuilding(_ buildingCoordinates: [CLLocationCoordinate2D])
        -> PropertyCardModel?
    {
        guard !properties.isEmpty else { return nil }

        let buildingCenter = calculateCenter(of: buildingCoordinates)
        var closestProperty: PropertyCardModel?
        var closestDistance = Double.infinity

        for property in properties {
            let distance = calculateDistance(from: buildingCenter, to: property.coordinate)
            if distance < closestDistance {
                closestDistance = distance
                closestProperty = property
            }
        }

        return closestProperty
    }

    /// Calculate center of coordinates
    private func calculateCenter(of coordinates: [CLLocationCoordinate2D]) -> CLLocationCoordinate2D
    {
        let avgLat = coordinates.map { $0.latitude }.reduce(0, +) / Double(coordinates.count)
        let avgLon = coordinates.map { $0.longitude }.reduce(0, +) / Double(coordinates.count)
        return CLLocationCoordinate2D(latitude: avgLat, longitude: avgLon)
    }

    /// Calculate distance between two coordinates
    private func calculateDistance(
        from coord1: CLLocationCoordinate2D, to coord2: CLLocationCoordinate2D
    ) -> Double {
        let latDiff = coord1.latitude - coord2.latitude
        let lonDiff = coord1.longitude - coord2.longitude
        return sqrt(latDiff * latDiff + lonDiff * lonDiff)
    }

    // MARK: - Density Analysis

    /// Find the group of properties around the densest point
    ///
    /// For each property, counts how many neighbors fall within the given radius.
    /// The property with the most neighbors is the density peak.
    /// Returns that property plus all its neighbors.
    private func findDensestGroup(
        of properties: [PropertyCardModel],
        radius: Double
    ) -> [PropertyCardModel] {
        guard properties.count > 1 else { return properties }

        let count = properties.count
        var neighborIndices: [[Int]] = Array(repeating: [], count: count)

        // Single pass: compute all pairwise distances, store neighbor indices
        for i in 0..<count {
            for j in (i + 1)..<count {
                let distance = calculateDistance(
                    from: properties[i].coordinate,
                    to: properties[j].coordinate
                )
                if distance <= radius {
                    neighborIndices[i].append(j)
                    neighborIndices[j].append(i)
                }
            }
        }

        // Find the property with the most neighbors
        var bestIndex = 0
        for i in 1..<count {
            if neighborIndices[i].count > neighborIndices[bestIndex].count {
                bestIndex = i
            }
        }

        // Collect the peak and its precomputed neighbors
        var group = [properties[bestIndex]]
        for neighborIndex in neighborIndices[bestIndex] {
            group.append(properties[neighborIndex])
        }

        return group
    }

    // MARK: - Bounding Box

    /// Coordinate bounds enclosing a set of points
    private struct CoordinateBounds {
        let minLatitude: Double
        let maxLatitude: Double
        let minLongitude: Double
        let maxLongitude: Double
    }

    /// Calculate the bounding box enclosing all property coordinates
    private func calculateBoundingBox(of properties: [PropertyCardModel]) -> CoordinateBounds {
        var minLatitude = Double.greatestFiniteMagnitude
        var maxLatitude = -Double.greatestFiniteMagnitude
        var minLongitude = Double.greatestFiniteMagnitude
        var maxLongitude = -Double.greatestFiniteMagnitude

        for property in properties {
            let latitude = property.coordinate.latitude
            let longitude = property.coordinate.longitude
            minLatitude = min(minLatitude, latitude)
            maxLatitude = max(maxLatitude, latitude)
            minLongitude = min(minLongitude, longitude)
            maxLongitude = max(maxLongitude, longitude)
        }

        return CoordinateBounds(
            minLatitude: minLatitude,
            maxLatitude: maxLatitude,
            minLongitude: minLongitude,
            maxLongitude: maxLongitude
        )
    }

    /// Calculate the zoom level that fits the given bounds within the viewport
    private func calculateZoomToFit(
        bounds: CoordinateBounds,
        viewSize: CGSize,
        padding: Double
    ) -> Double {
        let latitudeSpan = bounds.maxLatitude - bounds.minLatitude
        let longitudeSpan = bounds.maxLongitude - bounds.minLongitude

        let effectiveWidth = Double(viewSize.width) - (padding * 2)
        let effectiveHeight = Double(viewSize.height) - (padding * 2)

        guard latitudeSpan > 0, longitudeSpan > 0,
              effectiveWidth > 0, effectiveHeight > 0 else {
            return defaultZoom
        }

        // Web Mercator: at zoom z the world is 256 * 2^z pixels wide
        let longitudeZoom = log2(effectiveWidth * 360.0 / (longitudeSpan * 256.0))

        // Use Mercator projection to account for latitude distortion
        let minLatitudeRadians = bounds.minLatitude * .pi / 180.0
        let maxLatitudeRadians = bounds.maxLatitude * .pi / 180.0
        let mercatorSpan = log(tan(.pi / 4 + maxLatitudeRadians / 2))
            - log(tan(.pi / 4 + minLatitudeRadians / 2))
        let latitudeZoom = log2(effectiveHeight * 2.0 * .pi / (mercatorSpan * 256.0))

        let zoom = min(latitudeZoom, longitudeZoom)
        return max(1.0, min(zoom, 22.0))
    }

    // MARK: - Popup Management

    /// Show property popup for the given property
    func showPropertyPopup(for property: PropertyCardModel) {
        selectedPropertyForPopup = property
        isPopupPresented = true
    }

    /// Dismiss the property popup
    func dismissPropertyPopup() {
        isPopupPresented = false
        selectedPropertyForPopup = nil
    }
    
    // MARK: - Polygon Area Management
    
    /// Load polygon areas from service
    func loadPolygonAreas() async {
        do {
            let areas = try await PolygonAreaService.shared.fetchPolygonAreas()
            // Since MapTilerViewModel is @MainActor, we can directly assign
            self.polygonAreas = areas
            await addPolygonAreasToMap()
        } catch {
            // Handle error silently or log it
            print("⚠️ Failed to load polygon areas: \(error.localizedDescription)")
        }
    }
    
    /// Add polygon areas to the map
    private func addPolygonAreasToMap() async {
        for area in polygonAreas {
            await MapTilerManager.shared.addPolygonArea(
                coordinates: area.coordinatePoints,
                areaId: area.id,
                mapView: mapView
            )
        }
    }
    
    /// Show polygon area popup for the given area
    func showPolygonAreaPopup(for area: PolygonAreaModel) {
        selectedPolygonAreaForPopup = area
        isPolygonAreaPopupPresented = true
    }
    
    /// Dismiss the polygon area popup
    func dismissPolygonAreaPopup() {
        isPolygonAreaPopupPresented = false
        selectedPolygonAreaForPopup = nil
    }
}
