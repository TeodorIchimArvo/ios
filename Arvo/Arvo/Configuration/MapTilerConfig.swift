//
//  MapTilerConfig.swift
//  Arvo
//
//  Created by Farid Shabonov on 17.09.2025.
//

import Foundation
import MapTilerSDK
import MapKit

struct MapTilerConfig {
    // TODO: Replace with actual MapTiler API key
    // Get your API key from: https://cloud.maptiler.com/account/keys/
    static let apiKey = "AcilJw4VawrGoLFti3DD"
    
    // Alternative: Load from Info.plist for better security
    static var apiKeyFromPlist: String? {
        return Bundle.main.object(forInfoDictionaryKey: "MapTilerAPIKey") as? String
    }
    
    // Alternative: Load from environment variables
    static var apiKeyFromEnvironment: String? {
        return ProcessInfo.processInfo.environment["MAPTILER_API_KEY"]
    }
    
    // Get the API key from the most secure source available
    static var resolvedAPIKey: String {
        return apiKeyFromEnvironment ?? apiKeyFromPlist ?? apiKey
    }
    
    // Configure MapTiler SDK with API key
    static func configure() {
        Task {
            await MTConfig.shared.setAPIKey(resolvedAPIKey)
        }
    }
    
    // Validate API key format
    static func validateAPIKey() -> Bool {
        let key = resolvedAPIKey
        return !key.isEmpty && key != "YOUR_MAPTILER_API_KEY_HERE"
    }
}

// MARK: - MapTiler Style URLs
extension MapTilerConfig {
    
    // Base URL for MapTiler tiles
    static let baseTileURL = "https://api.maptiler.com/tiles"
    
    // Style URLs with API key
    static func styleURL(for style: MTMapReferenceStyle) -> String {
        let stylePath: String
        switch style {
        case .streets:
            stylePath = "streets-v2"
        case .satellite:
            stylePath = "satellite-v2"
        case .outdoor:
            stylePath = "outdoor-v2"
        case .basic:
            stylePath = "basic-v2"
        case .winter:
            stylePath = "winter-v2"
        case .dataviz:
            stylePath = "dataviz-v2"
        case .bright:
            stylePath = "bright-v2"
        case .topo:
            stylePath = "topo-v2"
        case .toner:
            stylePath = "toner-v2"
        case .backdrop:
            stylePath = "backdrop-v2"
        case .openStreetMap:
            stylePath = "openstreetmap-v2"
        case .aquarelle:
            stylePath = "aquarelle-v2"
        case .landscape:
            stylePath = "landscape-v2"
        case .ocean:
            stylePath = "ocean-v2"
        case .custom(_):
            stylePath = "streets-v2"
        @unknown default:
            stylePath = "streets-v2"
        }
        
        return "https://api.maptiler.com/maps/\(stylePath)/style.json?key=\(resolvedAPIKey)"
    }
    
    // Vector tile URL template
    static func vectorTileURL(tileset: String) -> String {
        return "\(baseTileURL)/\(tileset)/{z}/{x}/{y}.pbf?key=\(resolvedAPIKey)"
    }
    
    // Raster tile URL template
    static func rasterTileURL(tileset: String) -> String {
        return "\(baseTileURL)/\(tileset)/{z}/{x}/{y}.png?key=\(resolvedAPIKey)"
    }
    
    // Common tilesets
    enum Tileset: String, CaseIterable {
        case contours = "contours-v2"
        case terrain = "terrain-rgb"
        case hillshade = "hillshade"
        case satellite = "satellite"
        case openMapTiles = "openmaptiles"
        
        var url: String {
            return MapTilerConfig.vectorTileURL(tileset: self.rawValue)
        }
        
        var description: String {
            switch self {
            case .contours:
                return "Topographic Contours"
            case .terrain:
                return "Terrain RGB"
            case .hillshade:
                return "Hillshade"
            case .satellite:
                return "Satellite Imagery"
            case .openMapTiles:
                return "OpenMapTiles"
            }
        }
    }
}

// MARK: - MapTiler Geocoding Configuration
extension MapTilerConfig {
    
    static let geocodingBaseURL = "https://api.maptiler.com/geocoding"
    
    static func geocodingURL(query: String, limit: Int = 10) -> String {
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return "\(geocodingBaseURL)/\(encodedQuery).json?key=\(resolvedAPIKey)&limit=\(limit)"
    }
    
    static func reverseGeocodingURL(coordinate: CLLocationCoordinate2D) -> String {
        return "\(geocodingBaseURL)/\(coordinate.longitude),\(coordinate.latitude).json?key=\(resolvedAPIKey)"
    }
}

// MARK: - MapTiler Static Maps Configuration
extension MapTilerConfig {
    
    static let staticMapsBaseURL = "https://api.maptiler.com/maps/static"
    
    static func staticMapURL(
        center: CLLocationCoordinate2D,
        zoom: Int,
        width: Int = 512,
        height: Int = 512,
        style: MTMapReferenceStyle = .streets
    ) -> String {
        let stylePath: String
        switch style {
        case .streets:
            stylePath = "streets-v2"
        case .satellite:
            stylePath = "satellite-v2"
        case .outdoor:
            stylePath = "outdoor-v2"
        case .basic:
            stylePath = "basic-v2"
        case .winter:
            stylePath = "winter-v2"
        case .dataviz:
            stylePath = "dataviz-v2"
        case .bright:
            stylePath = "bright-v2"
        case .topo:
            stylePath = "topo-v2"
        case .toner:
            stylePath = "toner-v2"
        case .backdrop:
            stylePath = "backdrop-v2"
        case .openStreetMap:
            stylePath = "openstreetmap-v2"
        case .aquarelle:
            stylePath = "aquarelle-v2"
        case .landscape:
            stylePath = "landscape-v2"
        case .ocean:
            stylePath = "ocean-v2"
        case .custom(_):
            stylePath = "streets-v2"
        @unknown default:
            stylePath = "streets-v2"
        }
        
        return "\(staticMapsBaseURL)/\(stylePath)/\(center.longitude),\(center.latitude)/\(zoom)/\(width)x\(height).png?key=\(resolvedAPIKey)"
    }
}
