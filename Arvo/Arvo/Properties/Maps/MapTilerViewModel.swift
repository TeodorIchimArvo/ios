//
//  MapTilerViewModel.swift
//  Arvo
//
//  Created by Farid Shabonov on 17.09.2025.
//

import Foundation
import MapTilerSDK
import MapKit
import CoreLocation
import SwiftUI

// MARK: - MapTilerViewModel Protocol
@MainActor
protocol MapTilerViewModelProtocol: ObservableObject {
    var mapView: MTMapView { get }
    var properties: [PropertyData] { get set }
    var mapItems: [MTMarker] { get set }
    var isLoading: Bool { get }
    var errorMessage: String? { get set }
    
    func loadProperties()
    func resetCamera()
    func selectPropertyAtCoordinate(_ coordinate: CLLocationCoordinate2D) async
    func findClosestProperty(to coordinate: CLLocationCoordinate2D) async -> PropertyData?
    func addMarkers()
    func removeAllMarkers()
}

// MARK: - MapTilerViewModel Implementation
@MainActor
class MapTilerViewModel: MapTilerViewModelProtocol {
    // MARK: - Published Properties
    @Published var properties: [PropertyData] = []
    @Published var mapItems: [MTMarker] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // MARK: - Private Properties
    private(set) var mapView: MTMapView
    private let defaultCenter = CLLocationCoordinate2D(latitude: 25.1972, longitude: 55.2744) // Burj Khalifa
    private let defaultZoom: Double = 10.0
    
    // MapTiler manager for handling all MapTiler-specific operations
    let mapTilerManager: MapTilerManager
    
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
            referenceStyle: .custom(URL(string: "https://api.maptiler.com/maps/01997116-2e88-7000-9841-29e360371dbe/style.json?key=AcilJw4VawrGoLFti3DD")!)
        )
        
        // Initialize MapTiler manager
        self.mapTilerManager = MapTilerManager(mapView: self.mapView)
    }
    
    deinit {
        // Clean up building resources when view model is deallocated
        Task {
            await mapTilerManager.cleanupResources()
        }
    }
    
    // MARK: - Public Methods
    
    /// Load properties from data source
    func loadProperties() {
        isLoading = true
        errorMessage = nil
        
        Task {
            // TODO: Implement API Call here for loading properties once API will be done
            let loadedProperties = await loadSampleProperties()
            
            await MainActor.run {
                self.properties = loadedProperties
                self.isLoading = false
            }
            
            // Add markers and polygons after properties are loaded
            addMarkers()
            await mapTilerManager.addBuildingPolygonsToMap()
        }
    }
    
    /// Reset camera to default position
    func resetCamera() {
        Task {
            let options = MTFlyToOptions()
            await mapView.flyTo(defaultCenter, options: options, animationOptions: nil)
        }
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
            // MapTilerSDK doesn't have removeAllMarkers method
            // We need to remove markers individually or clear the mapItems array
            await MainActor.run {
                self.mapItems.removeAll()
            }
        }
    }
    
    /// Clean up all building resources (for manual cleanup if needed)
    func cleanupBuildingResources() {
        Task {
            await mapTilerManager.removeBuildingPolygonsFromMap()
        }
    }
    
    
    /// Load sample properties (replace with real data source)
    private func loadSampleProperties() async -> [PropertyData] {
        // Simulate network delay
        try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        return [
            PropertyData(
                coordinate: CLLocationCoordinate2D(latitude: 25.1972, longitude: 55.2744),
                title: "Burj Khalifa Residence",
                subtitle: "Downtown Dubai",
                price: "AED 15,000/month",
                type: .penthouse,
                features: ["3 Bedrooms", "2 Bathrooms", "City View", "Gym Access"]
            ),
            PropertyData(
                coordinate: CLLocationCoordinate2D(latitude: 25.2048, longitude: 55.2708),
                title: "Downtown Dubai Apartment",
                subtitle: "Business Bay",
                price: "AED 12,000/month",
                type: .apartment,
                features: ["2 Bedrooms", "2 Bathrooms", "Pool View", "Balcony"],
            ),
            PropertyData(
                coordinate: CLLocationCoordinate2D(latitude: 25.1881, longitude: 55.2796),
                title: "Business Bay Villa",
                subtitle: "Business Bay",
                price: "AED 18,000/month",
                type: .villa,
                features: ["4 Bedrooms", "3 Bathrooms", "Private Pool", "Garden"]
            ),
            PropertyData(
                coordinate: CLLocationCoordinate2D(latitude: 25.2284, longitude: 55.2603),
                title: "Marina Apartment",
                subtitle: "Dubai Marina",
                price: "AED 10,000/month",
                type: .apartment,
                features: ["1 Bedroom", "1 Bathroom", "Marina View", "Beach Access"]
            ),
            PropertyData(
                coordinate: CLLocationCoordinate2D(latitude: 25.0657, longitude: 55.1713),
                title: "JBR Beachfront",
                subtitle: "Jumeirah Beach Residence",
                price: "AED 14,000/month",
                type: .townhouse,
                features: ["2 Bedrooms", "2 Bathrooms", "Beach View", "Private Beach Access"]
            )
        ]
    }
    
    /// Add markers to the map view
    private func addMarkersToMap() async {
        // Clear existing markers first
        for marker in mapItems {
            await mapView.removeMarker(marker)
        }
        
        // Create new markers with property type-based icons
        var newMapItems: [MTMarker] = []
        
        for property in properties {
            // Create marker with the absolute simplest approach - no popup, no custom icon
            let marker = MTMarker(
                coordinates: property.coordinate
            )
            
            // Add marker to map
            await mapView.addMarker(marker)
            newMapItems.append(marker)
            
        }
        
        // Update map items on main actor
        await MainActor.run {
            self.mapItems = newMapItems
        }
        
        // Center the map on the markers after they're added
        if !properties.isEmpty {
            await centerMapOnProperties()
        }
    }
    
    /// Center the map on all properties to ensure markers are visible
    private func centerMapOnProperties() async {
        guard !properties.isEmpty else { return }
        
        // Calculate the center point of all properties
        let avgLatitude = properties.map { $0.coordinate.latitude }.reduce(0, +) / Double(properties.count)
        let avgLongitude = properties.map { $0.coordinate.longitude }.reduce(0, +) / Double(properties.count)
        let center = CLLocationCoordinate2D(latitude: avgLatitude, longitude: avgLongitude)
        
        // Create fly to options and center the map
        let options = MTFlyToOptions()
        await mapView.flyTo(center, options: options, animationOptions: nil)
    }
    
    /// Find the property closest to a given coordinate
    func findClosestProperty(to coordinate: CLLocationCoordinate2D) async -> PropertyData? {
        guard
            !properties.isEmpty,
            let geoJSONBuilding = await mapTilerManager.findBuildingInGeoJSON(at: coordinate) else {
            return nil
        }
        
        // ONLY check if tap is within any GeoJSON building polygon
        return findClosestPropertyToBuilding(geoJSONBuilding)
    }
    
    
    /// Find the closest property to a building
    private func findClosestPropertyToBuilding(_ buildingCoordinates: [CLLocationCoordinate2D]) -> PropertyData? {
        guard !properties.isEmpty else { return nil }
        
        let buildingCenter = calculateCenter(of: buildingCoordinates)
        var closestProperty: PropertyData?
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
    private func calculateCenter(of coordinates: [CLLocationCoordinate2D]) -> CLLocationCoordinate2D {
        let avgLat = coordinates.map { $0.latitude }.reduce(0, +) / Double(coordinates.count)
        let avgLon = coordinates.map { $0.longitude }.reduce(0, +) / Double(coordinates.count)
        return CLLocationCoordinate2D(latitude: avgLat, longitude: avgLon)
    }
    
    /// Calculate distance between two coordinates
    private func calculateDistance(from coord1: CLLocationCoordinate2D, to coord2: CLLocationCoordinate2D) -> Double {
        let latDiff = coord1.latitude - coord2.latitude
        let lonDiff = coord1.longitude - coord2.longitude
        return sqrt(latDiff * latDiff + lonDiff * lonDiff)
    }
}
