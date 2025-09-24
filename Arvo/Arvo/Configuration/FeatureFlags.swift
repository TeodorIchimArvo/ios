//
//  FeatureFlags.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import Foundation

// MARK: - Map Provider Enum
enum MapProvider: String, CaseIterable {
    case googleMaps = "google_maps"
    case appleMaps = "apple_maps"
    case mapTiles = "map_tiles"
}

// MARK: - Feature Flags Manager
class FeatureFlags: ObservableObject {
    static let shared = FeatureFlags()
    
    @Published var selectedMapProvider: MapProvider = .mapTiles
    
    private init() {
        loadMapProvider()
    }
    
    // MARK: - A/B Test Logic
    private func loadMapProvider() {
        // Check if user has a stored preference
        if let storedProvider = UserDefaults.standard.string(forKey: "map_provider"),
           let provider = MapProvider(rawValue: storedProvider) {
            selectedMapProvider = provider
            return
        }
        
        // A/B Test: Randomly assign 50/50 split
        let randomValue = Double.random(in: 0...1)
        let newProvider: MapProvider = randomValue < 0.5 ? .googleMaps : .appleMaps
        
        // Store the assignment for consistency
        UserDefaults.standard.set(newProvider.rawValue, forKey: "map_provider")
        selectedMapProvider = newProvider
        
        print("🧪 A/B Test: Assigned user to \(newProvider.rawValue)")
    }
    
    // MARK: - Manual Override (for testing)
    func setMapProvider(_ provider: MapProvider) {
        selectedMapProvider = provider
        UserDefaults.standard.set(provider.rawValue, forKey: "map_provider")
        print("🔧 Manual Override: Set map provider to \(provider.rawValue)")
    }
    
    // MARK: - Reset A/B Test (for testing)
    func resetABTest() {
        UserDefaults.standard.removeObject(forKey: "map_provider")
        loadMapProvider()
        print("🔄 A/B Test Reset: Reassigned user to \(selectedMapProvider.rawValue)")
    }
    
    // MARK: - Analytics Helper
    func getCurrentAssignment() -> String {
        return selectedMapProvider.rawValue
    }
}
