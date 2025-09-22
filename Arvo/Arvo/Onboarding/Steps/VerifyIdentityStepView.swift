//
//  VerifyIdentityStepView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

struct VerifyIdentityStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            // Explanation
            Text("Financial regulations require us to verify your identity before you can invest. This helps protect your investment and allows us to register you as the legal owner of each property you invest in.")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            
            // Upload area
            uploadArea
            
            // Error message
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.primaryOrange)
                    .padding(.top, 8)
            }
        }
    }
    
    private var uploadArea: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.badge.plus")
                .font(.system(size: 32, weight: .light))
                .foregroundStyle(Color.primaryOrange)
            
            Text("Upload Passport")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.black)
            
            Text("Tap to select your passport from your device")
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 135)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.filterBorderGray, style: StrokeStyle(lineWidth: 1, lineCap: .round, dash: [5]))
        )
        .onTapGesture {
            // Handle passport upload
            viewModel.handleAction(.startVerification)
        }
    }
}
