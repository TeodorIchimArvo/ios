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
                    set: { viewModel.updateUserData(\.password, value: $0) }
                ),
                emailPlaceholder: "Enter your email",
                passwordPlaceholder: "Password",
                errorMessage: nil, // Don't show errors when form is empty
                forgotPasswordText: "", // Empty string to hide forgot password
                onForgotPassword: nil, // No forgot password action for sign-up
                onEmailChange: { _ in
                    isEmailFieldFocused = true
                },
                onPasswordChange: { _ in
                    isPasswordFieldFocused = true
                }
            )
            
            // Password strength indicator (only show when password field is focused)
            if isPasswordFieldFocused {
                passwordStrengthIndicator
                    .padding(.top, 2)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                    .animation(.easeInOut(duration: 0.3), value: isPasswordFieldFocused)
            }
        }
    }
    

    private var passwordStrengthIndicator: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("At least 8 characters, containing a letter and a number.")
              .font(.system(size: 12, weight: .regular))
              .foregroundColor(.gray)

            VStack(alignment: .trailing, spacing: 2) {
                HStack(spacing: 4) {
                    ForEach(0..<4, id: \.self) { index in
                        Rectangle()
                            .fill(passwordStrengthColor(for: index))
                            .frame(height: 4)
                            .cornerRadius(2)
                    }
                }

                Text(passwordStrengthText)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(passwordStrengthTextColor)
            }
            .padding(.top, 4)
        }
    }
    
    private func passwordStrengthColor(for index: Int) -> Color {
        let strength = passwordStrength
        if index < strength {
            return Color.secondaryGreen2
        } else {
            return Color.filterBorderGray
        }
    }
    
    private var passwordStrength: Int {
        let password = viewModel.userData.password
        var strength = 0
        
        // Level 1: At least 6 characters
        if password.count >= 6 {
            strength += 1
        }
        
        // Level 2: At least 8 characters
        if password.count >= 8 {
            strength += 1
        }
        
        // Level 3: Contains letters and numbers
        if password.rangeOfCharacter(from: .letters) != nil && password.rangeOfCharacter(from: .decimalDigits) != nil {
            strength += 1
        }
        
        // Level 4: Contains symbols (for very strong)
        let symbolCharacterSet = CharacterSet(charactersIn: "!@#$%^&*()_+-=[]{}|;:,.<>?/~`")
        if password.rangeOfCharacter(from: symbolCharacterSet) != nil {
            strength += 1
        }
        
        let finalStrength = min(strength, 4) // Ensure we don't exceed 4 levels

        return finalStrength
    }
    
    private var passwordStrengthText: String {
        switch passwordStrength {
        case 0:
            return "Weak"
        case 1:
            return "Fair"
        case 2:
            return "Good"
        case 3:
            return "Strong"
        case 4:
            return "Very Strong"
        default:
            return "Weak"
        }
    }
    
    private var passwordStrengthTextColor: Color {
        let strength = passwordStrength
        if strength > 0 {
            return Color.secondaryGreen2
        } else {
            return Color.filterBorderGray
        }
    }
}
