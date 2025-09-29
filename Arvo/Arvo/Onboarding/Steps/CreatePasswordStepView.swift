import SwiftUI
import DesignSystem

struct CreatePasswordStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var isPasswordFieldFocused: Bool = false
    @State private var isConfirmPasswordFieldFocused: Bool = false
    @State private var isPasswordVisible: Bool = false
    @State private var isConfirmPasswordVisible: Bool = false
    @FocusState private var isPasswordFocused: Bool
    @FocusState private var isConfirmPasswordFocused: Bool
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        if isPasswordVisible {
                            TextField("Password", text: Binding(
                                get: { viewModel.userData.password },
                                set: { 
                                    viewModel.updateUserData(\.password, value: $0)
                                    isPasswordFieldFocused = true
                                }
                            ))
                            .focused($isPasswordFocused)
                        } else {
                            SecureField("Password", text: Binding(
                                get: { viewModel.userData.password },
                                set: { 
                                    viewModel.updateUserData(\.password, value: $0)
                                    isPasswordFieldFocused = true
                                }
                            ))
                            .focused($isPasswordFocused)
                        }
                        
                        Button(action: {
                            isPasswordVisible.toggle()
                        }) {
                            Image(systemName: isPasswordVisible ? "eye" : "eye.slash")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(Color(.darkGray))
                        }
                    }
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(passwordBorderColor, lineWidth: passwordBorderWidth)
                    )
                }
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        if isConfirmPasswordVisible {
                            TextField("Confirm Password", text: Binding(
                                get: { viewModel.userData.confirmPassword },
                                set: { 
                                    viewModel.updateUserData(\.confirmPassword, value: $0)
                                    isConfirmPasswordFieldFocused = true
                                }
                            ))
                            .focused($isConfirmPasswordFocused)
                        } else {
                            SecureField("Confirm Password", text: Binding(
                                get: { viewModel.userData.confirmPassword },
                                set: { 
                                    viewModel.updateUserData(\.confirmPassword, value: $0)
                                    isConfirmPasswordFieldFocused = true
                                }
                            ))
                            .focused($isConfirmPasswordFocused)
                        }
                        
                        Button(action: {
                            isConfirmPasswordVisible.toggle()
                        }) {
                            Image(systemName: isConfirmPasswordVisible ? "eye" : "eye.slash")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(Color(.darkGray))
                        }
                    }
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(.black)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(confirmPasswordBorderColor, lineWidth: confirmPasswordBorderWidth)
                    )
                }
            }
            Text("At least 8 characters, containing a letter and a number.")
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(.gray)
                .lineLimit(0)
            passwordStrengthIndicator
        }
    }
    
    private var passwordStrengthIndicator: some View {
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
                .foregroundStyle(passwordStrengthTextColor)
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
    
    private var passwordBorderColor: Color {
        if isPasswordFocused {
            return Color.primaryOrange
        } else {
            return Color.filterBorderGray
        }
    }
    
    private var passwordBorderWidth: CGFloat {
        if isPasswordFocused {
            return 2
        } else {
            return 1
        }
    }
    
    private var confirmPasswordBorderColor: Color {
        if isConfirmPasswordFocused {
            return Color.primaryOrange
        } else {
            return Color.filterBorderGray
        }
    }
    
    private var confirmPasswordBorderWidth: CGFloat {
        if isConfirmPasswordFocused {
            return 2
        } else {
            return 1
        }
    }
    
    private func isPasswordValid() -> Bool {
        let password = viewModel.userData.password
        let confirmPassword = viewModel.userData.confirmPassword
        
        return !password.isEmpty && 
               !confirmPassword.isEmpty && 
               password == confirmPassword &&
               password.count >= 8 &&
               password.rangeOfCharacter(from: .letters) != nil &&
               password.rangeOfCharacter(from: .decimalDigits) != nil
    }
}
