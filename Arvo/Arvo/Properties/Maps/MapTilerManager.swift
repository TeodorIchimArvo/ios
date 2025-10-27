//
//  MapTilerManager.swift
//  Arvo
//
//  Created by Farid Shabonov on 24.09.2025.
//

import Foundation
@preconcurrency import MapTilerSDK
import MapKit
import CoreLocation

// MARK: - MapTilerManager Protocol
protocol MapTilerManagerProtocol {
    var mapView: MTMapView { get }
    
    func addBuildingPolygonsToMap() async
    func removeBuildingPolygonsFromMap() async
    func findBuildingInGeoJSON(at coordinate: CLLocationCoordinate2D) async -> [CLLocationCoordinate2D]?
    func cleanupResources() async
}

// MARK: - MapTilerManager Implementation
@MainActor
class MapTilerManager: @preconcurrency MapTilerManagerProtocol {
    // MARK: - Properties
    private(set) var mapView: MTMapView
    
    // Store references to building layer and source for removal
    private var buildingLayer: MTLayer?
    private var buildingShadowLayer: MTLayer?
    private var buildingBorderLayer: MTLayer?
    private var buildingSource: MTSource?
    
    // MARK: - Initialization
    init(mapView: MTMapView) {
        self.mapView = mapView
    }
    
    deinit {
        // Note: Cleanup is handled explicitly via cleanupResources() method
        // Automatic cleanup in deinit would capture 'self' in a Task that outlives deinit
        // Callers should call cleanupResources() when done with the manager
    }
    
    // MARK: - Public Methods
    
    /// Add building polygons to the map using GeoJSON data
    func addBuildingPolygonsToMap() async {
        // Clean up existing building sources first
        await removeBuildingPolygonsFromMap()
        
        // Load GeoJSON data from remote API or local fallback
        guard let geoJSONData = await loadGeoJSONFromFile() else {
            print("Failed to load GeoJSON data from remote API and local fallback")
            return
        }
        
        // Add GeoJSON as a single source to the map
        await addGeoJSONSourceToMap(geoJSONData: geoJSONData)
    }
    
    /// Remove building polygons from the map
    func removeBuildingPolygonsFromMap() async {
        guard let style = mapView.style else { return }
        
        do {
            // Remove existing building layer if it exists
            if let layer = buildingLayer {
                try await style.removeLayer(layer)
                buildingLayer = nil
            }
        } catch {
            // Layer might not exist, that's okay
        }
        
        do {
            // Remove existing border layer if it exists
            if let borderLayer = buildingBorderLayer {
                try await style.removeLayer(borderLayer)
                buildingBorderLayer = nil
            }
        } catch {
            // Layer might not exist, that's okay
        }
        
        do {
            // Remove existing shadow layer if it exists
            if let shadowLayer = buildingShadowLayer {
                try await style.removeLayer(shadowLayer)
                buildingShadowLayer = nil
            }
        } catch {
            // Layer might not exist, that's okay
        }
        
        do {
            // Remove existing building source if it exists
            if let source = buildingSource {
                try await style.removeSource(source)
                buildingSource = nil
            }
        } catch {
            // Source might not exist, that's okay
        }
    }
    
    /// Find building in GeoJSON data at coordinate
    func findBuildingInGeoJSON(at coordinate: CLLocationCoordinate2D) async -> [CLLocationCoordinate2D]? {
        guard let geoJSONData = await loadGeoJSONFromFile(),
              let geoJSON = try? JSONSerialization.jsonObject(with: geoJSONData) as? [String: Any],
              let features = geoJSON["features"] as? [[String: Any]] else {
            return nil
        }
        
        for feature in features {
            if let geometry = feature["geometry"] as? [String: Any],
               let coordinates = geometry["coordinates"] as? [[[Double]]],
               let polygonCoordinates = coordinates.first {
                
                let buildingCoordinates = polygonCoordinates.map { coord in
                    CLLocationCoordinate2D(latitude: coord[1], longitude: coord[0])
                }
                
                if isPointInPolygon(coordinate: coordinate, polygon: buildingCoordinates) {
                    return buildingCoordinates
                }
            }
        }
        
        return nil
    }
    
    /// Clean up all resources (async version)
    func cleanupResources() async {
        await removeBuildingPolygonsFromMap()
    }
    
    // MARK: - Reusable Building Styling
    
    /// Add styled building layers (shadow, fill, border) to a source
    /// This method provides consistent building polygon styling across the app
    /// Returns the layers so they can be stored for later removal
    @discardableResult
    func addBuildingLayers(to sourceIdentifier: String, layerPrefix: String) async throws -> (shadow: MTFillLayer, fill: MTFillLayer, border: MTLineLayer) {
        guard let style = mapView.style else {
            let error = NSError(domain: "MapTilerManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Map style not available"])
            print("❌ Cannot add building layers: \(error.localizedDescription)")
            throw error
        }
        
        // Create shadow layer for depth effect (X:0, Y:0, Blur:12, Spread:0, #000000 24%)
        let shadowLayer = MTFillLayer(
            identifier: "\(layerPrefix)-shadow",
            sourceIdentifier: sourceIdentifier
        )
        shadowLayer.color = UIColor.black.withAlphaComponent(0.24) // 24% opacity
        
        // Add shadow layer first (underneath)
        try await style.addLayer(shadowLayer)
        
        // Create fill layer for buildings
        let fillLayer = MTFillLayer(
            identifier: "\(layerPrefix)-fill",
            sourceIdentifier: sourceIdentifier
        )
        // Fill color: #FFB796 (light peach from SVG)
        fillLayer.color = UIColor(red: 0xFF/255.0, green: 0xB7/255.0, blue: 0x96/255.0, alpha: 1.0)
        // Outline: white
        fillLayer.outlineColor = UIColor.white
        
        // Create line layer for the 3pt bold border
        let lineLayer = MTLineLayer(
            identifier: "\(layerPrefix)-border",
            sourceIdentifier: sourceIdentifier
        )
        lineLayer.color = UIColor.white
        lineLayer.width = 3.0 // 3pt bold border
        
        // Add main fill layer on top
        try await style.addLayer(fillLayer)
        
        // Add border line layer on top of fill
        try await style.addLayer(lineLayer)
        
        print("✅ Added styled building layers for: \(layerPrefix)")
        
        return (shadow: shadowLayer, fill: fillLayer, border: lineLayer)
    }
    
    // MARK: - Private Methods
    
    /// Load GeoJSON data from remote MapTiler API or local fallback
    private func loadGeoJSONFromFile() async -> Data? {
        let urlString = "https://api.maptiler.com/data/019977fd-890c-7e11-82aa-ad5c2bdee2b0/features.json?key=OO6FD8rYIctMCp0vOExv"
        
        guard let url = URL(string: urlString) else {
            print("Invalid URL: \(urlString)")
            return await loadLocalGeoJSON()
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            // Check HTTP response
            if let httpResponse = response as? HTTPURLResponse {
                print("HTTP Status: \(httpResponse.statusCode)")
                guard httpResponse.statusCode == 200 else {
                    print("Failed to fetch GeoJSON: HTTP \(httpResponse.statusCode)")
                    return await loadLocalGeoJSON()
                }
            }
            
            print("Successfully loaded GeoJSON from remote MapTiler API")
            return data
            
        } catch {
            print("Error loading GeoJSON from remote API: \(error)")
            
            // Fallback to local file if remote fails
            return await loadLocalGeoJSON()
        }
    }
    
    /// Fallback method to load local GeoJSON file
    private func loadLocalGeoJSON() async -> Data? {
        guard let path = Bundle.main.path(forResource: "testDataSet", ofType: "geojson") else { 
            print("Could not find local GeoJSON file")
            return nil 
        }
        
        do {
            let data = try Data(contentsOf: URL(fileURLWithPath: path))
            print("Successfully loaded local GeoJSON fallback")
            return data
        } catch {
            print("Error loading local GeoJSON file: \(error)")
            return nil
        }
    }
    
    /// Add GeoJSON data as a source to the map
    private func addGeoJSONSourceToMap(geoJSONData: Data) async {
        guard let style = mapView.style else { return }
        
        do {
            // Convert Data to String
            guard let jsonString = String(data: geoJSONData, encoding: .utf8) else {
                print("Failed to convert GeoJSON data to string")
                return
            }
            
            // Create GeoJSON source
            let source = MTGeoJSONSource(
                identifier: "buildings-source",
                jsonString: jsonString
            )
            
            // Add source to map
            try await style.addSource(source)
            
            // Store source reference for later removal
            self.buildingSource = source
            
            // Use reusable method for consistent styling and store returned layers
            let layers = try await addBuildingLayers(to: "buildings-source", layerPrefix: "buildings")
            
            // Store layer references for later removal
            self.buildingShadowLayer = layers.shadow
            self.buildingLayer = layers.fill
            self.buildingBorderLayer = layers.border
            
            print("Successfully added GeoJSON buildings to map")
            
        } catch {
            print("Error adding GeoJSON source to map: \(error)")
        }
    }
    
    /// Check if a point is inside a polygon using ray casting algorithm
    private func isPointInPolygon(coordinate: CLLocationCoordinate2D, polygon: [CLLocationCoordinate2D]) -> Bool {
        guard polygon.count >= 3 else { return false }
        
        let x = coordinate.longitude
        let y = coordinate.latitude
        var inside = false
        
        var j = polygon.count - 1
        for i in 0..<polygon.count {
            let xi = polygon[i].longitude
            let yi = polygon[i].latitude
            let xj = polygon[j].longitude
            let yj = polygon[j].latitude
            
            if ((yi > y) != (yj > y)) && (x < (xj - xi) * (y - yi) / (yj - yi) + xi) {
                inside = !inside
            }
            j = i
        }
        
        return inside
    }
}
