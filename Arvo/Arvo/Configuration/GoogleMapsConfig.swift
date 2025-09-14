//
//  GoogleMapsConfig.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import Foundation

struct GoogleMapsConfig {
    // TODO: Replace with your actual Google Maps API key
    // Get your API key from: https://console.cloud.google.com/google/maps-apis
    static let apiKey = "YOUR_API_KEY_HERE"
    
    // Alternative: Load from Info.plist or environment variables for better security
    static var apiKeyFromPlist: String? {
        return Bundle.main.object(forInfoDictionaryKey: "GoogleMapsAPIKey") as? String
    }
    
    // Alternative: Load from environment variables
    static var apiKeyFromEnvironment: String? {
        return ProcessInfo.processInfo.environment["GOOGLE_MAPS_API_KEY"]
    }
}
