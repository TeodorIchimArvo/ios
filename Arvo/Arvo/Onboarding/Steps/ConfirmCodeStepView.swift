//
//  ConfirmCodeStepView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

struct ConfirmCodeStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            // Instructions
            VStack(spacing: 8) {
                Text("Enter the 6-digit code from Arvo sent to")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                
                Text(viewModel.userData.email)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(Color.primaryOrange)
                    .multilineTextAlignment(.center)
            }
            
            // Verification code input
            VerificationCodeInput(
                code: Binding(
                    get: { viewModel.userData.verificationCode },
                    set: { viewModel.updateUserData(\.verificationCode, value: $0) }
                ),
                numberOfFields: 6
            )
            
            // Error message
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.primaryOrange)
                    .multilineTextAlignment(.center)
                    .padding(.top, 8)
            }
        }
    }
}
