//
//  ArvoApp.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import SwiftUI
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
        
        // Initialize Google Sign-In
        GoogleSignInHelper.shared.configure()
        
        // Initialize Supabase (this will be done automatically when Networking.shared is accessed)
        _ = Networking.shared
    }
    
}
