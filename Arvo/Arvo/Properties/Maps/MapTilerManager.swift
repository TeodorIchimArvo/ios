//
//  MapTilerManager.swift
//  Arvo
//
//  Created by Farid Shabonov on 24.09.2025.
//

import Foundation
@preconcurrency import MapTilerSDK
import CoreLocation
import UIKit.UIColor

// MARK: - MapTilerManager Protocol
protocol MapTilerManagerProtocol {
    func addBuildingPolygonsToMap(_ mapView: MTMapView) async
    func removeBuildingPolygonsFromMap(_ mapView: MTMapView) async
    func findBuildingInGeoJSON(at coordinate: CLLocationCoordinate2D) async -> [CLLocationCoordinate2D]?
    func cleanupResources(_ mapView: MTMapView) async
    func addPropertyPolygon(coordinates: [CLLocationCoordinate2D], propertyId: UUID, mapView: MTMapView) async
    func removePropertyPolygon(propertyId: UUID, mapView: MTMapView) async
    func addPolygonArea(coordinates: [CLLocationCoordinate2D], areaId: String, mapView: MTMapView) async
    func removePolygonArea(areaId: String, mapView: MTMapView) async
    func findPolygonAreaAtCoordinate(_ coordinate: CLLocationCoordinate2D) async -> String?
}

// MARK: - MapTilerManager Implementation
@MainActor
class MapTilerManager: @preconcurrency MapTilerManagerProtocol {
    // MARK: - Singleton
    static let shared = MapTilerManager()

    // MARK: - Properties
    // Cache GeoJSON data to avoid reloading
    private var cachedGeoJSONData: Data?
    private var isGeoJSONLoading = false

    // Track which map views have building polygons added
    // Key: ObjectIdentifier of MTMapView, Value: layer/source references
    private var mapViewLayers: [ObjectIdentifier: (shadow: MTLayer, fill: MTLayer, border: MTLayer, source: MTSource)] = [:]
    
    // Track property polygons by property ID
    // Key: UUID string, Value: (mapViewId, shadow layer, fill layer, border layer, source)
    private var propertyPolygons: [String: (mapViewId: ObjectIdentifier, shadow: MTLayer, fill: MTLayer, border: MTLayer, source: MTSource)] = [:]
    
    // Track polygon areas by area ID
    // Key: area ID string, Value: (mapViewId, shadow layer, fill layer, border layer, source, coordinates)
    private var polygonAreas: [String: (mapViewId: ObjectIdentifier, shadow: MTLayer, fill: MTLayer, border: MTLayer, source: MTSource, coordinates: [CLLocationCoordinate2D])] = [:]

    // MARK: - Initialization
    private init() {
        // Private init to enforce singleton pattern
    }

    deinit {
        // Cleanup will be handled per map view
    }
    
    // MARK: - Public Methods

    /// Add building polygons to the map using GeoJSON data
    func addBuildingPolygonsToMap(_ mapView: MTMapView) async {
        let mapViewId = ObjectIdentifier(mapView)

        // Check if this map view already has building polygons
        if mapViewLayers[mapViewId] != nil {
            print("Building polygons already added to this map view")
            return
        }

        // Load GeoJSON data (cached if already loaded)
        guard let geoJSONData = await loadGeoJSONFromFile() else {
            print("Failed to load GeoJSON data from remote API and local fallback")
            return
        }

        // Add GeoJSON as a single source to the map
        await addGeoJSONSourceToMap(mapView: mapView, geoJSONData: geoJSONData)
    }
    
    /// Remove building polygons from the map
    func removeBuildingPolygonsFromMap(_ mapView: MTMapView) async {
        let mapViewId = ObjectIdentifier(mapView)

        guard let style = mapView.style,
              let layers = mapViewLayers[mapViewId] else {
            return
        }

        do {
            // Remove layers in reverse order
            try await style.removeLayer(layers.border)
            try await style.removeLayer(layers.fill)
            try await style.removeLayer(layers.shadow)
            try await style.removeSource(layers.source)

            // Remove from tracking
            mapViewLayers.removeValue(forKey: mapViewId)

            print("✅ Removed building polygons from map view")
        } catch {
            print("❌ Error removing building polygons: \(error)")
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
    func cleanupResources(_ mapView: MTMapView) async {
        await removeBuildingPolygonsFromMap(mapView)
        // Also remove all property polygons for this map view
        let mapViewId = ObjectIdentifier(mapView)
        let polygonsToRemove = propertyPolygons.filter { $0.value.mapViewId == mapViewId }
        for (propertyId, _) in polygonsToRemove {
            if let uuid = UUID(uuidString: propertyId) {
                await removePropertyPolygon(propertyId: uuid, mapView: mapView)
            }
        }
    }
    
    /// Add property polygon to the map
    /// - Parameters:
    ///   - coordinates: Array of CLLocationCoordinate2D forming the polygon
    ///   - propertyId: UUID of the property
    ///   - mapView: The map view to add the polygon to
    func addPropertyPolygon(coordinates: [CLLocationCoordinate2D], propertyId: UUID, mapView: MTMapView) async {
        guard coordinates.count >= 3 else {
            print("⚠️ Property polygon requires at least 3 coordinates")
            return
        }
        
        let mapViewId = ObjectIdentifier(mapView)
        let propertyIdString = propertyId.uuidString
        
        // Check if polygon already exists
        if propertyPolygons[propertyIdString] != nil {
            print("Property polygon already exists for property: \(propertyIdString)")
            return
        }
        
        guard let style = mapView.style else {
            print("❌ Map style not available")
            return
        }
        
        do {
            // Convert coordinates to GeoJSON format
            // GeoJSON format: [[lng, lat], [lng, lat], ...]
            let geoJSONCoordinates = coordinates.map { coord in
                [coord.longitude, coord.latitude]
            }
            
            // Ensure polygon is closed (first and last points should be the same)
            var closedCoordinates = geoJSONCoordinates
            if closedCoordinates.first != closedCoordinates.last {
                closedCoordinates.append(closedCoordinates.first!)
            }
            
            // Create GeoJSON Feature
            let feature: [String: Any] = [
                "type": "Feature",
                "geometry": [
                    "type": "Polygon",
                    "coordinates": [closedCoordinates]
                ],
                "properties": [
                    "propertyId": propertyIdString
                ]
            ]
            
            let featureCollection: [String: Any] = [
                "type": "FeatureCollection",
                "features": [feature]
            ]
            
            // Convert to JSON string
            let jsonData = try JSONSerialization.data(withJSONObject: featureCollection, options: [])
            guard let jsonString = String(data: jsonData, encoding: .utf8) else {
                print("❌ Failed to convert GeoJSON to string")
                return
            }
            
            // Create unique source identifier
            let sourceId = "property-polygon-\(propertyIdString)"
            
            // Create GeoJSON source
            let source = MTGeoJSONSource(
                identifier: sourceId,
                jsonString: jsonString
            )
            
            // Add source to map
            try await style.addSource(source)
            
            // Add styled layers
            let layers = try await addBuildingLayers(
                to: sourceId,
                layerPrefix: "property-\(propertyIdString)",
                mapView: mapView
            )
            
            // Store references for later removal
            propertyPolygons[propertyIdString] = (
                mapViewId: mapViewId,
                shadow: layers.shadow,
                fill: layers.fill,
                border: layers.border,
                source: source
            )
            
            print("✅ Added property polygon for property: \(propertyIdString)")
            
        } catch {
            print("❌ Error adding property polygon: \(error)")
        }
    }
    
    /// Remove property polygon from the map
    /// - Parameters:
    ///   - propertyId: UUID of the property
    ///   - mapView: The map view to remove the polygon from
    func removePropertyPolygon(propertyId: UUID, mapView: MTMapView) async {
        let propertyIdString = propertyId.uuidString
        
        guard let style = mapView.style,
              let polygonData = propertyPolygons[propertyIdString] else {
            return
        }
        
        do {
            // Remove layers in reverse order
            try await style.removeLayer(polygonData.border)
            try await style.removeLayer(polygonData.fill)
            try await style.removeLayer(polygonData.shadow)
            try await style.removeSource(polygonData.source)
            
            // Remove from tracking
            propertyPolygons.removeValue(forKey: propertyIdString)
            
            print("✅ Removed property polygon for property: \(propertyIdString)")
        } catch {
            print("❌ Error removing property polygon: \(error)")
        }
    }
    
    // MARK: - Reusable Building Styling
    
    /// Add styled building layers (shadow, fill, border) to a source
    /// This method provides consistent building polygon styling across the app
    /// Returns the layers so they can be stored for later removal
    @discardableResult
    func addBuildingLayers(to sourceIdentifier: String, layerPrefix: String, mapView: MTMapView) async throws -> (shadow: MTFillLayer, fill: MTFillLayer, border: MTLineLayer) {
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
    
    /// Load GeoJSON data from remote MapTiler API or local fallback (with caching)
    private func loadGeoJSONFromFile() async -> Data? {
        // Return cached data if already loaded
        if let cachedData = cachedGeoJSONData {
            print("✅ Using cached GeoJSON data")
            return cachedData
        }

        // Wait if another load is in progress
        while isGeoJSONLoading {
            try? await Task.sleep(nanoseconds: 100_000_000) // 100ms
        }

        // Check again after waiting (might have been loaded by another task)
        if let cachedData = cachedGeoJSONData {
            print("✅ Using cached GeoJSON data (after wait)")
            return cachedData
        }

        // Set loading flag
        isGeoJSONLoading = true
        defer { isGeoJSONLoading = false }

        let urlString = "https://api.maptiler.com/data/019977fd-890c-7e11-82aa-ad5c2bdee2b0/features.json?key=OO6FD8rYIctMCp0vOExv"

        guard let url = URL(string: urlString) else {
            print("Invalid URL: \(urlString)")
            let data = await loadLocalGeoJSON()
            cachedGeoJSONData = data
            return data
        }

        do {
            let (data, response) = try await URLSession.shared.data(from: url)

            // Check HTTP response
            if let httpResponse = response as? HTTPURLResponse {
                print("HTTP Status: \(httpResponse.statusCode)")
                guard httpResponse.statusCode == 200 else {
                    print("Failed to fetch GeoJSON: HTTP \(httpResponse.statusCode)")
                    let fallbackData = await loadLocalGeoJSON()
                    cachedGeoJSONData = fallbackData
                    return fallbackData
                }
            }

            print("✅ Successfully loaded GeoJSON from remote MapTiler API (cached for future use)")
            cachedGeoJSONData = data
            return data

        } catch {
            print("Error loading GeoJSON from remote API: \(error)")

            // Fallback to local file if remote fails
            let fallbackData = await loadLocalGeoJSON()
            cachedGeoJSONData = fallbackData
            return fallbackData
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
    private func addGeoJSONSourceToMap(mapView: MTMapView, geoJSONData: Data) async {
        let mapViewId = ObjectIdentifier(mapView)
        guard let style = mapView.style else { return }

        do {
            // Convert Data to String
            guard let jsonString = String(data: geoJSONData, encoding: .utf8) else {
                print("Failed to convert GeoJSON data to string")
                return
            }

            // Create unique source identifier for this map view
            let sourceId = "buildings-source-\(mapViewId.hashValue)"

            // Create GeoJSON source
            let source = MTGeoJSONSource(
                identifier: sourceId,
                jsonString: jsonString
            )

            // Add source to map
            try await style.addSource(source)

            // Use reusable method for consistent styling and store returned layers
            let layers = try await addBuildingLayers(
                to: sourceId,
                layerPrefix: "buildings-\(mapViewId.hashValue)",
                mapView: mapView
            )

            // Store layer and source references for later removal
            mapViewLayers[mapViewId] = (
                shadow: layers.shadow,
                fill: layers.fill,
                border: layers.border,
                source: source
            )

            print("✅ Successfully added GeoJSON buildings to map view")

        } catch {
            print("❌ Error adding GeoJSON source to map: \(error)")
        }
    }
    
    /// Add polygon area to the map
    /// - Parameters:
    ///   - coordinates: Array of CLLocationCoordinate2D forming the polygon
    ///   - areaId: String identifier of the area
    ///   - mapView: The map view to add the polygon to
    func addPolygonArea(coordinates: [CLLocationCoordinate2D], areaId: String, mapView: MTMapView) async {
        guard coordinates.count >= 3 else {
            print("⚠️ Polygon area requires at least 3 coordinates")
            return
        }
        
        let mapViewId = ObjectIdentifier(mapView)
        
        // Check if polygon already exists
        if polygonAreas[areaId] != nil {
            print("Polygon area already exists for area: \(areaId)")
            return
        }
        
        guard let style = mapView.style else {
            print("❌ Map style not available")
            return
        }
        
        do {
            // Convert coordinates to GeoJSON format
            // GeoJSON format: [[lng, lat], [lng, lat], ...]
            let geoJSONCoordinates = coordinates.map { coord in
                [coord.longitude, coord.latitude]
            }
            
            // Ensure polygon is closed (first and last points should be the same)
            var closedCoordinates = geoJSONCoordinates
            if closedCoordinates.first != closedCoordinates.last {
                closedCoordinates.append(closedCoordinates.first!)
            }
            
            // Create GeoJSON Feature
            let feature: [String: Any] = [
                "type": "Feature",
                "geometry": [
                    "type": "Polygon",
                    "coordinates": [closedCoordinates]
                ],
                "properties": [
                    "areaId": areaId
                ]
            ]
            
            let featureCollection: [String: Any] = [
                "type": "FeatureCollection",
                "features": [feature]
            ]
            
            // Convert to JSON string
            let jsonData = try JSONSerialization.data(withJSONObject: featureCollection, options: [])
            guard let jsonString = String(data: jsonData, encoding: .utf8) else {
                print("❌ Failed to convert GeoJSON to string")
                return
            }
            
            // Create unique source identifier
            let sourceId = "area-polygon-\(areaId)"
            
            // Create GeoJSON source
            let source = MTGeoJSONSource(
                identifier: sourceId,
                jsonString: jsonString
            )
            
            // Add source to map
            try await style.addSource(source)
            
            // Add styled layers with distinct styling for polygon areas
            let layers = try await addPolygonAreaLayers(
                to: sourceId,
                layerPrefix: "area-\(areaId)",
                mapView: mapView
            )
            
            // Store references for later removal, including coordinates for hit testing
            polygonAreas[areaId] = (
                mapViewId: mapViewId,
                shadow: layers.shadow,
                fill: layers.fill,
                border: layers.border,
                source: source,
                coordinates: coordinates
            )
            
            print("✅ Added polygon area for area: \(areaId)")
            
        } catch {
            print("❌ Error adding polygon area: \(error)")
        }
    }
    
    /// Remove polygon area from the map
    /// - Parameters:
    ///   - areaId: String identifier of the area
    ///   - mapView: The map view to remove the polygon from
    func removePolygonArea(areaId: String, mapView: MTMapView) async {
        guard let style = mapView.style,
              let areaData = polygonAreas[areaId] else {
            return
        }
        
        do {
            // Remove layers in reverse order
            try await style.removeLayer(areaData.border)
            try await style.removeLayer(areaData.fill)
            try await style.removeLayer(areaData.shadow)
            try await style.removeSource(areaData.source)
            
            // Remove from tracking
            polygonAreas.removeValue(forKey: areaId)
            
            print("✅ Removed polygon area for area: \(areaId)")
        } catch {
            print("❌ Error removing polygon area: \(error)")
        }
    }
    
    /// Find polygon area at a given coordinate
    /// - Parameter coordinate: The coordinate to check
    /// - Returns: The area ID if found, nil otherwise
    func findPolygonAreaAtCoordinate(_ coordinate: CLLocationCoordinate2D) async -> String? {
        // Iterate through all polygon areas and check if coordinate is inside
        for (areaId, data) in polygonAreas {
            if isPointInPolygon(coordinate: coordinate, polygon: data.coordinates) {
                return areaId
            }
        }
        return nil
    }
    
    // MARK: - Polygon Area Styling
    
    /// Add styled polygon area layers (shadow, fill, border) to a source
    /// Uses distinct styling to differentiate from property polygons
    /// Returns the layers so they can be stored for later removal
    @discardableResult
    private func addPolygonAreaLayers(to sourceIdentifier: String, layerPrefix: String, mapView: MTMapView) async throws -> (shadow: MTFillLayer, fill: MTFillLayer, border: MTLineLayer) {
        guard let style = mapView.style else {
            let error = NSError(domain: "MapTilerManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Map style not available"])
            print("❌ Cannot add polygon area layers: \(error.localizedDescription)")
            throw error
        }
        
        // Create shadow layer for depth effect (lighter than property polygons)
        let shadowLayer = MTFillLayer(
            identifier: "\(layerPrefix)-shadow",
            sourceIdentifier: sourceIdentifier
        )
        shadowLayer.color = UIColor.black.withAlphaComponent(0.15) // 15% opacity (lighter than property polygons)
        
        // Add shadow layer first (underneath)
        try await style.addLayer(shadowLayer)
        
        // Create fill layer for polygon areas
        // Use a distinct color (blue tint) to differentiate from property polygons
        let fillLayer = MTFillLayer(
            identifier: "\(layerPrefix)-fill",
            sourceIdentifier: sourceIdentifier
        )
        // Fill color: Light blue with transparency (#4A90E2 with 30% opacity)
        fillLayer.color = UIColor(red: 0x4A/255.0, green: 0x90/255.0, blue: 0xE2/255.0, alpha: 0.3)
        // Outline: darker blue
        fillLayer.outlineColor = UIColor(red: 0x2E/255.0, green: 0x5A/255.0, blue: 0x9E/255.0, alpha: 1.0)
        
        // Create line layer for the border
        let lineLayer = MTLineLayer(
            identifier: "\(layerPrefix)-border",
            sourceIdentifier: sourceIdentifier
        )
        lineLayer.color = UIColor(red: 0x2E/255.0, green: 0x5A/255.0, blue: 0x9E/255.0, alpha: 1.0)
        lineLayer.width = 2.0 // 2pt border (thinner than property polygons)
        
        // Add main fill layer on top
        try await style.addLayer(fillLayer)
        
        // Add border line layer on top of fill
        try await style.addLayer(lineLayer)
        
        print("✅ Added styled polygon area layers for: \(layerPrefix)")
        
        return (shadow: shadowLayer, fill: fillLayer, border: lineLayer)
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
