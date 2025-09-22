//
//  LoginForm.swift
//  DesignSystem
//
//  Created by Konrad on 01.09.2025.
//

import SwiftUI

// MARK: - Login Form Component
public struct LoginForm: View {
    @Binding private var email: String
    @Binding private var password: String
    @State private var isSecure: Bool = true
    @FocusState private var isEmailFocused: Bool
    @FocusState private var isPasswordFocused: Bool
    
    private let emailPlaceholder: String
    private let passwordPlaceholder: String
    private let errorMessage: String?
    private let forgotPasswordText: String
    private let onForgotPassword: (() -> Void)?
    private let onEmailChange: ((String) -> Void)?
    private let onPasswordChange: ((String) -> Void)?
    private let showPasswordIcon: String
    private let hidePasswordIcon: String
    private let onPasswordVisibilityToggle: (() -> Void)?
    
    public init(
        email: Binding<String>,
        password: Binding<String>,
        emailPlaceholder: String,
        passwordPlaceholder: String,
        errorMessage: String? = nil,
        forgotPasswordText: String,
        onForgotPassword: (() -> Void)? = nil,
        onEmailChange: ((String) -> Void)? = nil,
        onPasswordChange: ((String) -> Void)? = nil,
        showPasswordIcon: String = "eye",
        hidePasswordIcon: String = "eye.slash",
        onPasswordVisibilityToggle: (() -> Void)? = nil
    ) {
        self._email = email
        self._password = password
        self.emailPlaceholder = emailPlaceholder
        self.passwordPlaceholder = passwordPlaceholder
        self.errorMessage = errorMessage
        self.forgotPasswordText = forgotPasswordText
        self.onForgotPassword = onForgotPassword
        self.onEmailChange = onEmailChange
        self.onPasswordChange = onPasswordChange
        self.showPasswordIcon = showPasswordIcon
        self.hidePasswordIcon = hidePasswordIcon
        self.onPasswordVisibilityToggle = onPasswordVisibilityToggle
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(spacing: 0) {
                TextField(emailPlaceholder, text: $email)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(.black)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.white)
                    .focused($isEmailFocused)
                    .onChange(of: email) { _, newValue in
                        onEmailChange?(newValue)
                    }
                    .cornerRadius(8, corners: [.topLeft, .topRight])
                    .overlay(
                        RoundedCorner(radius: 8, corners: [.topLeft, .topRight])
                            .stroke(emailBorderColor, lineWidth: emailBorderWidth)
                    )
                    .zIndex(isEmailFocused ? 100 : 0)

                HStack {
                    if isSecure {
                        SecureField(passwordPlaceholder, text: $password)
                            .focused($isPasswordFocused)
                    } else {
                        TextField(passwordPlaceholder, text: $password)
                            .focused($isPasswordFocused)
                    }
                    
                    Button(action: {
                        if let onPasswordVisibilityToggle = onPasswordVisibilityToggle {
                            onPasswordVisibilityToggle()
                        } else {
                            isSecure.toggle()
                        }
                    }) {
                        Image(systemName: isSecure ? hidePasswordIcon : showPasswordIcon)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(Color(.darkGray))
                    }
                }
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(.black)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.white)
                .onChange(of: password) { _, newValue in
                    onPasswordChange?(newValue)
                }
                .cornerRadius(8, corners: [.bottomLeft, .bottomRight])
                .overlay(
                    RoundedCorner(radius: 8, corners: [.bottomLeft, .bottomRight])
                        .stroke(passwordBorderColor, lineWidth: passwordBorderWidth)
                )
                .zIndex(isPasswordFocused ? 100 : 0)
            }
            
            // Error message (if any)
            if let errorMessage = errorMessage, !errorMessage.isEmpty {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color(.primaryOrange))
                    
                    Text(errorMessage)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color(.primaryOrange))
                    
                    Spacer()
                }
            }
            
            // Forgot password link (always show if provided)
            if let onForgotPassword = onForgotPassword {
                HStack {
                    Spacer()
                    Button(forgotPasswordText) {
                        onForgotPassword()
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color(.darkGray))
                }
            }
        }
    }
    
    private var emailBorderColor: Color {
        if let errorMessage = errorMessage, !errorMessage.isEmpty {
            return Color(.primaryOrange)
        } else if isEmailFocused {
            return Color(.primaryOrange)
        } else {
            return Color.filterBorderGray
        }
    }
    
    private var emailBorderWidth: CGFloat {
        if let errorMessage = errorMessage, !errorMessage.isEmpty {
            return 2
        } else if isEmailFocused {
            return 2
        } else {
            return 1
        }
    }
    
    private var passwordBorderColor: Color {
        if let errorMessage = errorMessage, !errorMessage.isEmpty {
            return Color(.primaryOrange)
        } else if isPasswordFocused {
            return Color(.primaryOrange)
        } else {
            return Color.filterBorderGray
        }
    }
    
    private var passwordBorderWidth: CGFloat {
        if let errorMessage = errorMessage, !errorMessage.isEmpty {
            return 2
        } else if isPasswordFocused {
            return 2
        } else {
            return 1
        }
    }
}
