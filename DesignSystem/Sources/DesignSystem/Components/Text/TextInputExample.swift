//
//  TextInputExample.swift
//  DesignSystem
//
//  Created by Konrad on 01.09.2025.
//

import SwiftUI

public struct TextInputExample: View {
    // Default TextInput states
    @State private var firstName = ""
    @State private var lastName = ""
    @State private var email = ""
    @State private var dateOfBirth = ""
    @State private var citizenship = ""
    @State private var residency = ""
    
    // LoginForm states
    @State private var loginEmail = "viktoria@pxl.wtf"
    @State private var loginPassword = "B621r4xo"
    @State private var loginEmailError = ""
    @State private var loginPasswordError = "B621r4xo"
    
    // PhoneNumberInput states
    @State private var phoneNumber = ""
    @State private var phoneNumberError = ""
    
    // VerificationCodeInput states
    @State private var verificationCode6 = "J6"
    @State private var verificationCode4 = "12"
    @State private var verificationCode8 = ""
    
    // Error states
    @State private var errorEmail = ""
    @State private var errorPhone = ""
    
    public init() {}
    
    public var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Default TextInput Examples
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Default TextInput")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        TextInput(
                            text: $firstName,
                            placeholder: "First Name"
                        )
                        
                        TextInput(
                            text: $lastName,
                            placeholder: "Last Name"
                        )
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    
                    // PhoneNumberInput Examples
                    VStack(alignment: .leading, spacing: 16) {
                        Text("PhoneNumberInput")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        PhoneNumberInput(
                            phoneNumber: $phoneNumber,
                            phonePlaceholder: "Enter your phone number",
                            countryPickerTitle: "Choose Country",
                            doneButtonText: "Select",
                            defaultCountry: Country(name: "United Arab Emirates", code: "AE", flag: "🇦🇪", phoneCode: "+971")
                        )
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    
                    // LoginForm Examples
                    VStack(alignment: .leading, spacing: 16) {
                        Text("LoginForm")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        // Plain Login Form
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Plain Login Form")
                                .font(.headline)
                                .foregroundStyle(.primary)
                            
                            LoginForm(
                                email: $loginEmail,
                                password: $loginPassword,
                                emailPlaceholder: "Email Address",
                                passwordPlaceholder: "Password",
                                forgotPasswordText: "Forgot Password?",
                                onForgotPassword: {
                                    print("Forgot password tapped")
                                }
                            )
                        }
                        
                        // Login Form with Error
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Login Form with Error")
                                .font(.headline)
                                .foregroundStyle(.primary)
                            
                            LoginForm(
                                email: $loginEmail,
                                password: $loginPassword,
                                emailPlaceholder: "Email",
                                passwordPlaceholder: "Password",
                                errorMessage: "Invalid Password",
                                forgotPasswordText: "Forgot Password?",
                                onForgotPassword: {
                                    print("Forgot password tapped")
                                }
                            )
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    
                    // VerificationCodeInput Examples
                    VStack(alignment: .leading, spacing: 16) {
                        Text("VerificationCodeInput")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        // 6-digit code
                        VStack(alignment: .leading, spacing: 8) {
                            Text("6-digit Verification Code")
                                .font(.headline)
                                .foregroundStyle(.primary)
                            
                            Text("Enter the 6-digit code sent to your phone")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            
                            VerificationCodeInput(code: $verificationCode6, numberOfFields: 6)
                        }
                        
                        // 4-digit code
                        VStack(alignment: .leading, spacing: 8) {
                            Text("4-digit Verification Code")
                                .font(.headline)
                                .foregroundStyle(.primary)
                            
                            Text("Enter the 4-digit code")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            
                            VerificationCodeInput(code: $verificationCode4, numberOfFields: 4)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    
                    // Error States
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Error States")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        TextInput(
                            text: $errorEmail,
                            placeholder: "Email",
                            validationType: .email,
                            errorMessage: "Please enter a valid email address",
                            errorIcon: "exclamationmark.triangle.fill"
                        )
                        
                        TextInput(
                            text: $errorPhone,
                            placeholder: "Phone Number",
                            validationType: .phoneNumber,
                            errorMessage: "Please enter a valid phone number",
                            errorIcon: "exclamationmark.circle.fill"
                        )
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                }
                .padding()
            }
            .background(Color(.secondaryGray))
            .navigationTitle("TextInput Examples")
        }
    }
}

// MARK: - Preview
struct TextInputExample_Previews: PreviewProvider {
    static var previews: some View {
        TextInputExample()
    }
}
