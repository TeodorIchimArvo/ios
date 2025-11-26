//
//  SignUpStepView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

struct SignUpStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var isEmailFieldFocused: Bool = false
    @State private var isPasswordFieldFocused: Bool = false
    
    var body: some View {
        VStack(spacing: 20) {
            // Login form
            LoginForm(
                email: Binding(
                    get: { viewModel.userData.email },
                    set: { 
                        viewModel.updateUserData(\.email, value: $0)
                        // Show password requirements when user starts typing email
                        if !$0.isEmpty {
                            isEmailFieldFocused = true
                        }
                    }
                ),
                password: Binding(
                    get: { viewModel.userData.password },
                    set: { 
                        viewModel.updateUserData(\.password, value: $0)
                        // Show password strength indicator when password is not empty
                        if !$0.isEmpty {
                            isPasswordFieldFocused = true
                        }
                    }
                ),
                emailPlaceholder: "Enter your email",
                passwordPlaceholder: "Password",
                errorMessage: viewModel.errorMessage,
                forgotPasswordText: "", // Empty string to hide forgot password
                onForgotPassword: nil, // No forgot password action for sign-up
                onEmailChange: { _ in
                    isEmailFieldFocused = true
                },
                onPasswordChange: { _ in
                    isPasswordFieldFocused = true
                }
            )
            
            // Password strength indicator (show when password field is focused or password is not empty)
            if isPasswordFieldFocused || !viewModel.userData.password.isEmpty {
                passwordStrengthIndicator
                    .padding(.top, 2)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                    .animation(.easeInOut(duration: 0.3), value: isPasswordFieldFocused)
            }
        }
        .onAppear {
            // Show password strength indicator if password is already filled (e.g., when switching from sign-in)
            if !viewModel.userData.password.isEmpty {
                isPasswordFieldFocused = true
            }
        }
    }

    private var passwordStrengthIndicator: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(passwordHelpText)
              .font(.blinker(size: 12))
              .foregroundColor(.gray)
              .padding(.bottom, 2)

            VStack(alignment: .trailing, spacing: 2) {
                HStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { index in
                        Rectangle()
                            .fill(passwordStrengthColor(for: index))
                            .frame(height: 4)
                            .cornerRadius(2)
                    }
                }

                Text(passwordStrengthText)
                    .font(.blinkerSemiBold(size: 12))
                    .foregroundColor(passwordStrengthTextColor)
            }
            .padding(.top, 2)
        }
    }
    
    private func passwordStrengthColor(for index: Int) -> Color {
        let level = passwordStrengthLevel
        if index < level {
            return Color.secondaryGreen2
        } else {
            return Color.filterBorderGray
        }
    }
    
    private var passwordStrength: Int {
        let password = viewModel.userData.password
        var score = 0
        
        // Length ≥ 8: Basic minimum (+1 point)
        if password.count >= 8 {
            score += 1
        }
        
        // Length ≥ 12: Bonus for longer passwords (+1 point)
        if password.count >= 12 {
            score += 1
        }
        
        // Contains uppercase letter (A-Z) (+1 point)
        if password.rangeOfCharacter(from: .uppercaseLetters) != nil {
            score += 1
        }
        
        // Contains lowercase letter (a-z) (+1 point)
        if password.rangeOfCharacter(from: .lowercaseLetters) != nil {
            score += 1
        }
        
        // Contains number (0-9) (+1 point)
        if password.rangeOfCharacter(from: .decimalDigits) != nil {
            score += 1
        }
        
        // Contains symbol (!@#$%^&* etc.) (+1 point)
        let hasSpecialChars = password.rangeOfCharacter(from: CharacterSet(charactersIn: "!@#$%^&*()_+-=[]{}|;:,.<>?")) != nil
        if hasSpecialChars {
            score += 1
        }
        
        return score
    }
    
    private var passwordStrengthLevel: Int {
        let score = passwordStrength
        // Score 0-2: Weak (1)
        // Score 3-4: Medium (2) 
        // Score 5-6: Strong (3)
        if score <= 2 {
            return 1
        } else if score <= 4 {
            return 2
        } else {
            return 3
        }
    }
    
    private var passwordStrengthText: String {
        switch passwordStrengthLevel {
        case 1:
            return "Weak"
        case 2:
            return "Medium"
        case 3:
            return "Strong"
        default:
            return "Weak"
        }
    }
    
    private var passwordStrengthTextColor: Color {
        let level = passwordStrengthLevel
        if level >= 2 { // Medium or Strong
            return Color.secondaryGreen2
        } else {
            return Color.filterBorderGray
        }
    }
    
    private var passwordHelpText: String {
        return "Add uppercase letters, numbers or symbols to strengthen your password."
    }
}
