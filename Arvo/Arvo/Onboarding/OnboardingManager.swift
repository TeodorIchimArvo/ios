//
//  OnboardingManager.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import Combine
import Networking

@MainActor
public class OnboardingManager: ObservableObject {
    // MARK: - Published Properties
    @Published public var isOnboardingPresented: Bool = false
    @Published public var currentFlow: OnboardingFlowType = .unified  // Default to unified email-first flow
    @Published public var onboardingCompleted: Bool = false
    
    // MARK: - Private Properties
    private var cancellables = Set<AnyCancellable>()
    private let authService = AuthService.shared
    
    // MARK: - Singleton
    public static let shared = OnboardingManager()
    
    private init() {
        // Check if onboarding has been completed before
        onboardingCompleted = UserDefaults.standard.bool(forKey: "onboarding_completed")

        // Listen for authentication changes
        authService.$isAuthenticated
            .sink { [weak self] isAuthenticated in
                print("🔍 OnboardingManager - auth state changed: \(isAuthenticated)")
                self?.handleAuthenticationChange(isAuthenticated)
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Private Methods
    
    private func handleAuthenticationChange(_ isAuthenticated: Bool) {
        // If user becomes authenticated via unified flow, let them continue through steps
        if isAuthenticated && !onboardingCompleted {
            print("✅ User authenticated via \(currentFlow), continuing onboarding flow")
            // Don't complete onboarding yet - let them continue through the steps
        }
        // If user becomes unauthenticated, handle sign out
        if !isAuthenticated {
            print("🚪 User signed out, resetting onboarding")
            resetOnboardingOnSignOut()
        }
    }
    
    // MARK: - Public Methods
    public func startOnboarding(flow: OnboardingFlowType = .unified) {
        currentFlow = flow
        isOnboardingPresented = true
    }

    /// Clears any persisted onboarding progress (step index + user data) and
    /// launches the flow from step 0. Used by the dev "Run Onboarding" trigger
    /// so it always starts at Terms & Conditions regardless of saved state.
    public func startFreshOnboarding(flow: OnboardingFlowType) {
        let allKeys = UserDefaults.standard.dictionaryRepresentation().keys
        for key in allKeys where
            key.starts(with: "onboarding_progress_step_index") ||
            key.starts(with: "onboarding_user_data") {
            UserDefaults.standard.removeObject(forKey: key)
        }
        startOnboarding(flow: flow)
    }
    
    public func startVerificationFlow() {
        print("🔍 OnboardingManager - Starting verification flow")
        currentFlow = .verification
        isOnboardingPresented = true
        print("   - currentFlow set to: \(currentFlow)")
        print("   - isOnboardingPresented set to: \(isOnboardingPresented)")
    }
    
    public func completeOnboarding() {
        onboardingCompleted = true
        isOnboardingPresented = false
        
        // Persist onboarding completion
        UserDefaults.standard.set(true, forKey: "onboarding_completed")
        print("✅ Onboarding completed and persisted")

        // Trigger confetti celebration
        ConfettiManager.shared.triggerConfetti(particleCount: 100, duration: 5.0)
        
        // Check if verification banner should be shown
        Task { @MainActor in
            await VerificationBannerManager.shared.checkVerificationStatus()
        }
    }
    
    public func resetOnboarding() {
        onboardingCompleted = false
        UserDefaults.standard.removeObject(forKey: "onboarding_completed")
    }
    
    /// Clear all app data for testing (debug only)
    public func clearAllData() {
        onboardingCompleted = false
        UserDefaults.standard.removeObject(forKey: "onboarding_completed")
    }
    
    /// Reset onboarding when user signs out (optional behavior)
    public func resetOnboardingOnSignOut() {
        print("🚪 OnboardingManager - Resetting onboarding on sign out")
        resetOnboarding()
        // Also dismiss any active onboarding flow and reset to default flow
        isOnboardingPresented = false
        // Reset to unified flow for new users after sign out
        currentFlow = .unified
        print("   - isOnboardingPresented set to: \(isOnboardingPresented)")
        print("   - currentFlow reset to: \(currentFlow)")
        
        // Clear all onboarding progress data from UserDefaults
        // This ensures no verification flow state persists
        let allKeys = UserDefaults.standard.dictionaryRepresentation().keys
        for key in allKeys {
            if key.starts(with: "onboarding_progress_step_index") || 
               key.starts(with: "onboarding_user_data") ||
               key == "onboarding_completed" {
                UserDefaults.standard.removeObject(forKey: key)
                print("🗑️ Cleared onboarding data: \(key)")
            }
        }
    }
    
    public func dismissOnboarding() {
        isOnboardingPresented = false
    }
    
    // MARK: - Configuration Helpers
    public func getConfiguration(for flow: OnboardingFlowType) -> OnboardingConfiguration {
        return OnboardingConfiguration(flowType: flow)
    }
    
    public func getCustomConfiguration(
        for flow: OnboardingFlowType,
        steps: [OnboardingStep]? = nil,
        allowBackNavigation: Bool = true,
        allowSkipSteps: Bool = false,
        autoAdvanceOnCompletion: Bool = true
    ) -> OnboardingConfiguration {
        return OnboardingConfiguration(
            flowType: flow,
            steps: steps,
            allowBackNavigation: allowBackNavigation,
            allowSkipSteps: allowSkipSteps,
            autoAdvanceOnCompletion: autoAdvanceOnCompletion
        )
    }
}

// MARK: - View Extension for Easy Integration
public extension View {
    func onboardingOverlay() -> some View {
        self.overlay {
            if OnboardingManager.shared.isOnboardingPresented {
                OnboardingView(
                    configuration: OnboardingManager.shared.getConfiguration(
                        for: OnboardingManager.shared.currentFlow
                    )
                )
                .onDisappear {
                    OnboardingManager.shared.dismissOnboarding()
                }
            }
        }
    }
    
    func onboardingOverlay(configuration: OnboardingConfiguration) -> some View {
        self.overlay {
            if OnboardingManager.shared.isOnboardingPresented {
                OnboardingView(configuration: configuration)
                    .onDisappear {
                        OnboardingManager.shared.dismissOnboarding()
                    }
            }
        }
    }
}
