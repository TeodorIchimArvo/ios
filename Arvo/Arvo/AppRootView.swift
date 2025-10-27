//
//  AppRootView.swift
//  Arvo
//
//  Created by Assistant on 15.01.2025.
//

import SwiftUI
import Networking

struct AppRootView: View {
    @EnvironmentObject private var authService: AuthService
    @EnvironmentObject private var onboardingManager: OnboardingManager
    @State private var isInitialized = false
    
    var body: some View {
        Group {
            if !isInitialized {
                // Show loading screen while checking auth state
                LoadingView()
            } else if shouldShowOnboarding {
                // Show onboarding if not completed or user not authenticated
                OnboardingView(
                    configuration: onboardingManager.getConfiguration(
                        for: onboardingManager.currentFlow
                    )
                )
                .onDisappear {
                    handleOnboardingCompletion()
                }
            } else {
                // Show main app
                TabsHolderView()
            }
        }
        .confettiOverlay()
        .onAppear {
            checkAppState()
        }
        .onChange(of: authService.isAuthenticated) { _, isAuthenticated in
            // Re-evaluate app state when authentication changes
            if isInitialized {
                checkAppState()
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var shouldShowOnboarding: Bool {
        // Show onboarding if:
        // 1. Onboarding has never been completed, OR
        // 2. User is not authenticated
        return !onboardingManager.onboardingCompleted || !authService.isAuthenticated
    }
    
    // MARK: - Private Methods
    
    private func checkAppState() {
        // Small delay to ensure auth state is properly initialized
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            isInitialized = true
            
            // If user is not authenticated and onboarding is completed,
            // reset onboarding to show it again
            if !authService.isAuthenticated && onboardingManager.onboardingCompleted {
                onboardingManager.resetOnboarding()
            }
            
            // Debug logging
            print("🔍 AppRootView - checkAppState:")
            print("   - isAuthenticated: \(authService.isAuthenticated)")
            print("   - onboardingCompleted: \(onboardingManager.onboardingCompleted)")
            print("   - shouldShowOnboarding: \(shouldShowOnboarding)")
        }
    }
    
    private func handleOnboardingCompletion() {
        // This will be called when onboarding is dismissed
        // The onboarding completion is handled by the OnboardingManager
        // when the user successfully completes the flow
    }
}

// MARK: - Loading View
struct LoadingView: View {
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                ProgressView()
                    .scaleEffect(1.2)
                    .tint(.primaryOrange)
                
                Text("Loading...")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.darkGray)
            }
        }
    }
}

#Preview {
    AppRootView()
        .environmentObject(AuthService.shared)
        .environmentObject(OnboardingManager.shared)
}
