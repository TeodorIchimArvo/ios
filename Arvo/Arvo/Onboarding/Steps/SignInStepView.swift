//
//  SignInStepView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

struct SignInStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            // Login form
            LoginForm(
                email: Binding(
                    get: { viewModel.userData.email },
                    set: { viewModel.updateUserData(\.email, value: $0) }
                ),
                password: Binding(
                    get: { viewModel.userData.password },
                    set: { viewModel.updateUserData(\.password, value: $0) }
                ),
                emailPlaceholder: "Enter your email",
                passwordPlaceholder: "Password",
                errorMessage: viewModel.errorMessage,
                forgotPasswordText: "Forgot Password?",
                onForgotPassword: {
                    viewModel.handleAction(.forgotPassword)
                }
            )
        }
    }
}
