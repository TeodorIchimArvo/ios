//
//  EmailEntryStepView.swift
//  Arvo
//
//  Created for unified email-first OTP authentication flow.
//

import SwiftUI
import DesignSystem

struct EmailEntryStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @FocusState private var isEmailFocused: Bool

    var body: some View {
        VStack(spacing: 20) {
            // Email input field
            TextField("Email", text: Binding(
                get: { viewModel.userData.email },
                set: { viewModel.updateUserData(\.email, value: $0) }
            ))
            .textContentType(.emailAddress)
            .keyboardType(.emailAddress)
            .autocapitalization(.none)
            .disableAutocorrection(true)
            .focused($isEmailFocused)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color(red: 251/255, green: 251/255, blue: 249/255)) // #fbfbf9
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(borderColor, lineWidth: 1)
            )
            .cornerRadius(12)
            .font(.blinker(size: 16))
            .foregroundColor(.darkGray)

            // Error message
            if let errorMessage = viewModel.errorMessage {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.primaryOrange)

                    Text(errorMessage)
                        .font(.blinker(size: 14))
                        .foregroundColor(.primaryOrange)
                        .multilineTextAlignment(.leading)

                    Spacer()
                }
                .padding(.horizontal, 4)
            }
        }
        .onAppear {
            // Focus email field when view appears
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                isEmailFocused = true
            }
        }
    }

    private var borderColor: Color {
        if viewModel.errorMessage != nil {
            return .primaryOrange
        } else if isEmailFocused {
            return .primaryOrange
        } else {
            return .filterBorderGray
        }
    }
}
