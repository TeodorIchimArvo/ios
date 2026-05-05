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

    private let placeholderColor = Color(red: 105/255, green: 112/255, blue: 119/255) // #697077
    private let textColor = Color(red: 33/255, green: 39/255, blue: 42/255) // #21272A

    var body: some View {
        VStack(spacing: 20) {
            // Email input field
            TextField(
                "",
                text: Binding(
                    get: { viewModel.userData.email },
                    set: { viewModel.updateUserData(\.email, value: $0) }
                ),
                prompt: Text("Email").foregroundColor(placeholderColor)
            )
            .textContentType(.emailAddress)
            .keyboardType(.emailAddress)
            .autocapitalization(.none)
            .disableAutocorrection(true)
            .focused($isEmailFocused)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(red: 251/255, green: 251/255, blue: 249/255)) // #fbfbf9
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(borderColor, lineWidth: 1)
            )
            .cornerRadius(12)
            .font(.blinker(size: 16))
            .foregroundColor(textColor)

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
        let defaultBorder = Color(red: 130/255, green: 123/255, blue: 119/255).opacity(0.4) // UI/Card Outline1
        let activeBorder = Color(red: 175/255, green: 167/255, blue: 162/255) // #AFA7A2 (Sand 7)
        if viewModel.errorMessage != nil {
            return .primaryOrange
        } else if isEmailFocused {
            return activeBorder
        } else {
            return defaultBorder
        }
    }
}
