//
//  AuthService.swift
//  Networking
//
//  Created by Konrad on 15.01.2025.
//

import Foundation
import Supabase
import Auth
import AuthenticationServices
import UIKit

/// Authentication service for handling all auth operations
@MainActor
public class AuthService: ObservableObject {
    public static let shared = AuthService()
    
    private let supabaseManager = SupabaseClientManager.shared
    private let auth: AuthClient
    
    @Published public var currentUser: Auth.User?
    @Published public var isAuthenticated: Bool = false
    @Published public var isLoading: Bool = false
    @Published public var errorMessage: String?
    
    private init() {
        self.auth = supabaseManager.auth
        
        // Initialize user state with synchronous access
        self.currentUser = supabaseManager.currentUser
        self.isAuthenticated = supabaseManager.isAuthenticated
        
        // Listen for auth state changes
        Task {
            for await state in auth.authStateChanges {
                switch state.event {
                case .signedIn:
                    self.currentUser = state.session?.user
                    self.isAuthenticated = true
                case .signedOut:
                    self.currentUser = nil
                    self.isAuthenticated = false
                case .tokenRefreshed:
                    self.currentUser = state.session?.user
                default:
                    break
                }
            }
        }
    }
    
    // MARK: - Email Authentication
    
    /// Sign up with email and password
    public func signUp(email: String, password: String) async throws -> AuthResponse {
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await auth.signUp(
                email: email,
                password: password
            )
            isLoading = false
            return response
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Sign in with email and password
    public func signIn(email: String, password: String) async throws -> Session {
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await auth.signIn(
                email: email,
                password: password
            )
            isLoading = false
            return response
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Send password reset email
    public func resetPassword(email: String) async throws {
        isLoading = true
        errorMessage = nil
        
        do {
            try await auth.resetPasswordForEmail(email)
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Resend email confirmation
    public func resendEmailConfirmation(email: String) async throws {
        isLoading = true
        errorMessage = nil
        
        do {
            try await auth.resend(
                email: email,
                type: .signup
            )
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Verify OTP code for email confirmation
    public func verifyOTP(email: String, token: String, type: EmailOTPType) async throws -> AuthResponse {
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await auth.verifyOTP(
                email: email,
                token: token,
                type: type
            )
            isLoading = false
            return response
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    // MARK: - Google Authentication
    
    /// Sign in with Google using ID token
    /// This method should be called from the main app after Google Sign-In
    public func signInWithGoogleToken(_ idToken: String) async throws -> Session {
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await auth.signInWithIdToken(
                credentials: .init(
                    provider: .google,
                    idToken: idToken
                )
            )
            
            isLoading = false
            return response
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    // MARK: - Apple Authentication
    
    /// Sign in with Apple
    public func signInWithApple() async throws -> Session {
        isLoading = true
        errorMessage = nil
        
        do {
            let request = ASAuthorizationAppleIDProvider().createRequest()
            request.requestedScopes = [.fullName, .email]
            
            let controller = ASAuthorizationController(authorizationRequests: [request])
            let coordinator = AppleSignInCoordinator()
            
            let result = try await coordinator.performRequest(controller)
            
            guard let appleIDCredential = result.credential as? ASAuthorizationAppleIDCredential,
                  let identityToken = appleIDCredential.identityToken,
                  let idTokenString = String(data: identityToken, encoding: .utf8) else {
                throw AuthError.authenticationError("Failed to get Apple ID token")
            }
            
            // Sign in to Supabase with Apple token
            let response = try await auth.signInWithIdToken(
                credentials: .init(
                    provider: .apple,
                    idToken: idTokenString
                )
            )
            
            isLoading = false
            return response
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    // MARK: - Sign Out
    
    /// Sign out the current user
    public func signOut() async throws {
        isLoading = true
        errorMessage = nil
        
        do {
            try await auth.signOut()
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    // MARK: - Helper Methods
    
    /// Extract user-friendly error message from any error
    public func extractErrorMessage(from error: Error) -> String {
        // Check if it's a Supabase AuthError
        if let authError = error as? Supabase.AuthError {
            switch authError {
            case .missingExpClaim:
                return "Authentication token is missing expiration claim. Please sign in again."
            case .malformedJWT:
                return "Authentication token is malformed. Please sign in again."
            case .missingURL:
                return "Authentication URL is missing. Please check your configuration."
            case .invalidRedirectScheme:
                return "Invalid redirect scheme. Please check your configuration."
            case .sessionMissing:
                return "Session not found. Please sign in again."
            case .weakPassword(message: let message, reasons: let reasons):
                var errorMessage = "Password is too weak."
                if !message.isEmpty {
                    errorMessage = message
                }
                if !reasons.isEmpty {
                    errorMessage += " Requirements: \(reasons.joined(separator: ", "))"
                }
                return errorMessage
            case .api(message: let message, errorCode: let errorCode, underlyingData: _, underlyingResponse: _):
                // Handle specific API error codes
                switch errorCode.rawValue {
                case "email_address_invalid":
                    return "Please enter a valid email address."
                case "invalid_credentials":
                    return "Invalid email or password. Please check your credentials."
                case "email_not_confirmed":
                    return "Please check your email and confirm your account before signing in."
                case "user_not_found":
                    return "No account found with this email address."
                case "signup_disabled":
                    return "Account creation is currently disabled."
                case "email_rate_limit_exceeded":
                    return "Too many requests. Please wait a moment before trying again."
                case "sms_rate_limit_exceeded":
                    return "Too many SMS requests. Please wait a moment before trying again."
                case "invalid_token":
                    return "Invalid verification code. Please try again."
                case "token_expired":
                    return "Verification code has expired. Please request a new one."
                case "conflict":
                    return "Account already exists with this email address."
                case "too_many_requests":
                    return "Too many requests. Please wait a moment before trying again."
                default:
                    return message.isEmpty ? "Authentication failed. Please try again." : message
                }
            case .pkceGrantCodeExchange(message: let message, error: _, code: _):
                return message.isEmpty ? "Authentication failed. Please try again." : message
            case .implicitGrantRedirect(message: let message):
                return message.isEmpty ? "Authentication redirect failed. Please try again." : message
            }
        }
        
        // Check if it's a custom AuthError
        if let customAuthError = error as? AuthError {
            return customAuthError.localizedDescription
        }
        
        // Fallback to localized description
        return error.localizedDescription
    }
}

// MARK: - Apple Sign-In Coordinator

private class AppleSignInCoordinator: NSObject, ASAuthorizationControllerDelegate {
    private var continuation: CheckedContinuation<ASAuthorization, Error>?
    
    func performRequest(_ controller: ASAuthorizationController) async throws -> ASAuthorization {
        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            controller.delegate = self
            controller.presentationContextProvider = self
            controller.performRequests()
        }
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        continuation?.resume(returning: authorization)
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        continuation?.resume(throwing: error)
    }
}

extension AppleSignInCoordinator: ASAuthorizationControllerPresentationContextProviding {
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            fatalError("No window found")
        }
        return window
    }
}
