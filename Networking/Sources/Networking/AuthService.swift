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
#if canImport(UIKit)
import UIKit
#endif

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
        
        print("🔐 AuthService initialized")
        print("   - Initial user: \(currentUser?.email ?? "None")")
        print("   - Initial auth state: \(isAuthenticated)")
        
        // Listen for auth state changes
        Task {
            for await state in auth.authStateChanges {
                print("🔄 Auth state changed: \(state.event)")
                switch state.event {
                case .signedIn:
                    print("   ✅ User signed in: \(state.session?.user.email ?? "No email")")
                    self.currentUser = state.session?.user
                    self.isAuthenticated = true
                case .signedOut:
                    print("   🚪 User signed out")
                    self.currentUser = nil
                    self.isAuthenticated = false
                case .tokenRefreshed:
                    print("   🔄 Token refreshed for: \(state.session?.user.email ?? "No email")")
                    self.currentUser = state.session?.user
                    self.isAuthenticated = true
                case .initialSession:
                    print("   🔑 Initial session restored: \(state.session?.user.email ?? "No email")")
                    self.currentUser = state.session?.user
                    self.isAuthenticated = state.session != nil
                default:
                    print("   ℹ️ Other auth event: \(state.event)")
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
        print("📧 AuthService - Resending email confirmation to: \(email)")
        isLoading = true
        errorMessage = nil
        
        do {
            try await auth.resend(
                email: email,
                type: .signup
            )
            print("✅ AuthService - Email confirmation resent successfully")
            isLoading = false
        } catch {
            print("❌ AuthService - Failed to resend email confirmation: \(error.localizedDescription)")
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
    
    /// Sign in with Google using Supabase OAuth flow
    public func signInWithOAuth(provider: Provider) async throws -> Session {
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await auth.signInWithOAuth(
                provider: provider,
                redirectTo: URL(string: "arvo://auth/callback")
            )
            
            isLoading = false
            return response
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Sign in with Google using ID token
    /// This method should be called from the main app after Google Sign-In
    public func signInWithGoogleToken(idToken: String, accessToken: String) async throws -> Session {
        isLoading = true
        errorMessage = nil
        
        do {
            let response = try await auth.signInWithIdToken(
                credentials: OpenIDConnectCredentials(
                    provider: .google,
                    idToken: idToken,
                    accessToken: accessToken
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
        print("🚪 AuthService - Starting sign out...")
        isLoading = true
        errorMessage = nil
        
        do {
            try await supabaseManager.signOut()
            print("✅ AuthService - Sign out successful")
            isLoading = false
        } catch {
            print("❌ AuthService - Sign out failed: \(error.localizedDescription)")
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Delete the current user's account
    public func deleteAccount() async throws {
        print("🗑️ AuthService - Starting account deletion...")
        isLoading = true
        errorMessage = nil
        
        do {
            // Use the admin API to delete the user
            if let userId = auth.currentUser?.id {
                try await auth.admin.deleteUser(id: userId)
                print("✅ AuthService - Account deletion successful")
                isLoading = false
            }
        } catch {
            print("❌ AuthService - Account deletion failed: \(error.localizedDescription)")
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Check if user is properly authenticated by fetching private data
    public func checkAuthenticationStatus() async throws -> Bool {
        print("🔐 AuthService - Checking authentication status...")
        
        do {
            // Try to fetch user data that requires authentication
            let user = try await auth.user()
            print("✅ AuthService - User is authenticated: \(user.email ?? "No email")")
            print("   - User ID: \(user.id)")
            print("   - Email confirmed: \(user.emailConfirmedAt != nil)")
            return true
        } catch {
            print("❌ AuthService - User is not authenticated: \(error.localizedDescription)")
            return false
        }
    }
    
    /// Get the user's display name from auth metadata
    public var displayName: String? {
        guard let user = currentUser else { return nil }
        
        // Try to get display name from metadata
        if let displayNameJSON = user.userMetadata["display_name"],
           let displayName = displayNameJSON.stringValue, !displayName.isEmpty {
            return displayName
        }
        
        // Fallback: construct from first and last name
        let firstName = user.userMetadata["first_name"]?.stringValue ?? ""
        let lastName = user.userMetadata["last_name"]?.stringValue ?? ""
        
        if !firstName.isEmpty || !lastName.isEmpty {
            return "\(firstName) \(lastName)".trimmingCharacters(in: .whitespaces)
        }
        
        // Final fallback: use email
        return user.email
    }
    
    /// Update user metadata with display name and other profile information
    public func updateUserMetadata(displayName: String, firstName: String, lastName: String) async throws {
        guard let user = currentUser else {
            throw NSError(domain: "AuthService", code: 401, userInfo: [NSLocalizedDescriptionKey: "No authenticated user"])
        }
        
        // Update user metadata
        var updatedMetadata = user.userMetadata
        updatedMetadata["display_name"] = try AnyJSON(displayName)
        updatedMetadata["first_name"] = try AnyJSON(firstName)
        updatedMetadata["last_name"] = try AnyJSON(lastName)

        // Update the user profile
        try await auth.update(user: UserAttributes(
            data: updatedMetadata
        ))
        
        print("✅ Updated auth display name: \(displayName)")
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
        #if canImport(UIKit)
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else {
            fatalError("No window found")
        }
        return window
        #else
        fatalError("Apple Sign-In not supported on this platform")
        #endif
    }
}
