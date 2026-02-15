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
                    .font(.blinker(size: 16))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)

                Text(viewModel.userData.email)
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(.darkGray)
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
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.primaryOrange)
                    .multilineTextAlignment(.center)
                    .padding(.top, 8)
            }

            // Resend code timer/button (for unified flow)
            if viewModel.configuration.flowType == .unified {
                resendCodeView
                    .padding(.top, 8)
            }
        }
    }

    // MARK: - Resend Code View
    @ViewBuilder
    private var resendCodeView: some View {
        if viewModel.resendCountdown > 0 {
            // Show countdown timer
            (Text("Resend code in ")
                .font(.blinker(size: 14))
                .foregroundColor(.gray)
            + Text("\(formattedCountdown)s")
                .font(.blinkerSemiBold(size: 14))
                .foregroundColor(.darkGray))
        } else {
            // Show resend button
            Button(action: {
                viewModel.resendOTP()
            }) {
                Text("Resend Code")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundColor(.primaryOrange)
            }
            .disabled(viewModel.state == .loading)
        }
    }

    // Format countdown as MM:SS
    private var formattedCountdown: String {
        let minutes = viewModel.resendCountdown / 60
        let seconds = viewModel.resendCountdown % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
