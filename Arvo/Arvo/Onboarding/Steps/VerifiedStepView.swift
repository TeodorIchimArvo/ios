//
//  VerifiedStepView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

struct VerifiedStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var badgeScale: CGFloat = 0
    @State private var badgeOpacity: Double = 0

    var body: some View {
        VStack(spacing: 0) {
            // Verification badge icon
            ZStack {
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 64))
                    .foregroundColor(.secondaryGreen2)
            }
            .scaleEffect(badgeScale)
            .opacity(badgeOpacity)
        }
        .onAppear {
            startSuccessAnimation()
        }
    }

    private func startSuccessAnimation() {
        withAnimation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.2)) {
            badgeScale = 1.0
        }

        withAnimation(.easeOut(duration: 0.3).delay(0.2)) {
            badgeOpacity = 1.0
        }
    }
}
