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
            rootContent
                .onOpenURL { url in
                    // Handle OAuth redirect from Supabase
                    print("🔗 App opened with URL: \(url)")
                    // Supabase OAuth uses web callback URL, check if it's the Supabase callback
                    if url.absoluteString.contains("supabase.co/auth/v1/callback") || url.scheme == "arvo" {
                        // Handle Supabase OAuth callback
                        Task {
                            do {
                                _ = try await authService.handleOAuthCallback(url: url)
                                print("✅ OAuth callback handled successfully")
                            } catch {
                                print("❌ Failed to handle OAuth callback: \(error.localizedDescription)")
                            }
                        }
                    }
                }
        }
    }
    
    @ViewBuilder
    private var rootContent: some View {
        #if DEBUG
        if FundingTimelinePreviewHost.isActive {
            FundingTimelinePreviewHost()
        } else {
            AppRootView()
                .environmentObject(authService)
                .environmentObject(onboardingManager)
        }
        #else
        AppRootView()
            .environmentObject(authService)
            .environmentObject(onboardingManager)
        #endif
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
