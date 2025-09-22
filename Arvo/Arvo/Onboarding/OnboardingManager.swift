//
//  OnboardingManager.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import Combine

@MainActor
public class OnboardingManager: ObservableObject {
    // MARK: - Published Properties
    @Published public var isOnboardingPresented: Bool = false
    @Published public var currentFlow: OnboardingFlowType = .signUp
    @Published public var onboardingCompleted: Bool = false
    
    // MARK: - Private Properties
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Singleton
    public static let shared = OnboardingManager()
    
    private init() {
        // Check if onboarding has been completed before
        onboardingCompleted = UserDefaults.standard.bool(forKey: "onboarding_completed")
    }
    
    // MARK: - Public Methods
    public func startOnboarding(flow: OnboardingFlowType = .signUp) {
        currentFlow = flow
        isOnboardingPresented = true
    }
    
    public func completeOnboarding() {
        onboardingCompleted = true
        isOnboardingPresented = false
        
        // Save completion status
        UserDefaults.standard.set(true, forKey: "onboarding_completed")
    }
    
    public func resetOnboarding() {
        onboardingCompleted = false
        UserDefaults.standard.removeObject(forKey: "onboarding_completed")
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
