//
//  OnboardingExampleView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI

struct OnboardingExampleView: View {
    @StateObject private var onboardingManager = OnboardingManager.shared
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Onboarding Demo")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Tap the buttons below to test different onboarding flows")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            VStack(spacing: 16) {
                // Sign Up Flow
                Button("Start Sign Up Flow") {
                    onboardingManager.startOnboarding(flow: .unified)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                
                // Log In Flow
                Button("Start Log In Flow") {
                    onboardingManager.startOnboarding(flow: .unified)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                
                // Custom Flow
                Button("Start Custom Flow") {
                    let customSteps: [OnboardingStep] = [
                        .welcome,
                        .signIn,
                        .confirmCode,
                        .loading
                    ]
                    
                    let customConfig = onboardingManager.getCustomConfiguration(
                        for: .unified,
                        steps: customSteps,
                        allowBackNavigation: true,
                        allowSkipSteps: true,
                        autoAdvanceOnCompletion: true
                    )
                    
                    // You would use this with the custom configuration
                    onboardingManager.startOnboarding(flow: .unified)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                
                // Reset Onboarding
                Button("Reset Onboarding") {
                    onboardingManager.resetOnboarding()
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .foregroundColor(.red)
            }
            
            Spacer()
            
            // Status
            VStack(spacing: 8) {
                Text("Onboarding Status:")
                    .font(.headline)
                
                Text("Completed: \(onboardingManager.onboardingCompleted ? "Yes" : "No")")
                    .font(.body)
                    .foregroundColor(onboardingManager.onboardingCompleted ? .green : .orange)
                
                Text("Currently Presented: \(onboardingManager.isOnboardingPresented ? "Yes" : "No")")
                    .font(.body)
                    .foregroundColor(onboardingManager.isOnboardingPresented ? .blue : .gray)
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(12)
        }
        .padding()
        .onboardingOverlay()
    }
}

// MARK: - Preview
struct OnboardingExampleView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingExampleView()
    }
}
