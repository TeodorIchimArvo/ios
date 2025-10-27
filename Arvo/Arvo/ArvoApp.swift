//
//  ArvoApp.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import SwiftUI
import GoogleMaps
@preconcurrency import MapTilerSDK
import Networking
import DesignSystem

@main
struct ArvoApp: App {
    @StateObject private var authService = AuthService.shared
    @StateObject private var onboardingManager = OnboardingManager.shared
    
    init() {
        thirdPartyLibsInitialization()
    }
    
    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environmentObject(authService)
                .environmentObject(onboardingManager)
        }
    }
    
    private func thirdPartyLibsInitialization() {
        // Register custom fonts from Design System
        FontRegistration.registerFonts()

        //MARK: Open map tiles
        MapTilerConfig.configure()

        // Initialize Google Maps SDK with your API key
        // Try to get API key from environment variables first, then fallback to config
        let apiKey = GoogleMapsConfig.apiKeyFromEnvironment ??
                    GoogleMapsConfig.apiKeyFromPlist ??
                    GoogleMapsConfig.apiKey
        
        // Only initialize if we have a valid API key (not the placeholder)
        if apiKey != "YOUR_API_KEY_HERE" && !apiKey.isEmpty {
            GMSServices.provideAPIKey(apiKey)
        } else {
            print("⚠️ Google Maps API key not configured. Please add your API key to GoogleMapsConfig.swift")
        }
        
        // Initialize Google Sign-In
        GoogleSignInHelper.shared.configure()
        
        // Initialize Supabase (this will be done automatically when Networking.shared is accessed)
        _ = Networking.shared
    }
    
}
