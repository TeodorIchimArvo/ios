//
//  WelcomeStepView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

struct WelcomeStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            // Features preview (title and subtitle are handled by OnboardingView header)
            featuresPreview
        }
    }
    
    private var featuresPreview: some View {
        VStack(spacing: 12) {
            featureRow(icon: .chartIcon, title: "Track your investments", description: "Monitor your portfolio performance")
            featureRow(icon: .plantFill, title: "Grow your wealth", description: "Smart investment opportunities")
            featureRow(icon: .twoCoins, title: "Earn returns", description: "Passive income from real estate")
        }
        .padding(.top, 20)
    }
    
    private func featureRow(icon: Image, title: String, description: String) -> some View {
        HStack(spacing: 12) {
            icon
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 24, height: 24)
                .foregroundColor(Color.primaryOrange)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.black)

                Text(description)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(.gray)
            }
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
    }
}
