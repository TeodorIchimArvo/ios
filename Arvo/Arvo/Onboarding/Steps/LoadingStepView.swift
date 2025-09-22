//
//  LoadingStepView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

struct LoadingStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var hasStarted = false
    
    var body: some View {
        VStack(spacing: 24) {
            // Loading animation
            AnimatedLoader(
                frameDuration: 0.25,
                size: 200,
                color: .primaryOrange
            )
            
            // Loading text
            VStack(spacing: 8) {
                Text("Good things take a second... we're setting up your space")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
            }
        }
        .onAppear {
            // Only start animation if this is the current step and we haven't started yet
            if viewModel.currentStep == .loading && !hasStarted {
                hasStarted = true
                startLoadingAnimation()
            }
        }
        .onChange(of: viewModel.currentStep) { _, newStep in
            // Start animation when loading step becomes active
            if newStep == .loading && !hasStarted {
                hasStarted = true
                startLoadingAnimation()
            }
        }
    }
    
    private func startLoadingAnimation() {
        // Auto-advance after 3 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            viewModel.handleAction(.next)
        }
    }
}
