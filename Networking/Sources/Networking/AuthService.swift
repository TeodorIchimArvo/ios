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

    /// Send OTP to email for passwordless authentication
    /// Works for both new and existing users - Supabase determines which after verification
    public func sendOTP(email: String) async throws {
        print("📧 AuthService - Sending OTP to: \(email)")
        isLoading = true
        errorMessage = nil

        do {
            try await auth.signInWithOTP(email: email)
            print("✅ AuthService - OTP sent successfully")
            isLoading = false
        } catch {
            print("❌ AuthService - Failed to send OTP: \(error.localizedDescription)")
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }

    /// Verify OTP for passwordless authentication (unified flow)
    /// Returns the session and whether the user is new (profile incomplete)
    public func verifyPasswordlessOTP(email: String, token: String) async throws -> AuthResponse {
        print("🔐 AuthService - Verifying passwordless OTP for: \(email)")
        isLoading = true
        errorMessage = nil

        do {
            let response = try await auth.verifyOTP(
                email: email,
                token: token,
                type: .email
            )
            print("✅ AuthService - Passwordless OTP verification successful")
            isLoading = false
            return response
        } catch {
            print("❌ AuthService - Passwordless OTP verification failed: \(error.localizedDescription)")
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
            // Use Supabase web callback URL - Supabase will handle the redirect
            // The app will intercept the callback through the web callback URL
            let supabaseURL = SupabaseConfig.shared.supabaseURL
            let callbackURL = URL(string: "\(supabaseURL)/auth/v1/callback")!
            
            let response = try await auth.signInWithOAuth(
                provider: provider,
                redirectTo: callbackURL
            )
            
            isLoading = false
            return response
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        }
    }
    
    /// Handle OAuth callback URL from Supabase
    public func handleOAuthCallback(url: URL) async throws -> Session {
        print("🔗 AuthService - Handling OAuth callback: \(url)")
        do {
            let session = try await auth.session(from: url)
            print("✅ AuthService - OAuth callback handled successfully")
            return session
        } catch {
            print("❌ AuthService - Failed to handle OAuth callback: \(error.localizedDescription)")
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
    
    /// Temporary storage for Apple name and email data (only available on first sign-in)
    private var lastAppleNameData: (givenName: String?, familyName: String?)? = nil
    private var lastAppleEmail: String? = nil
    
    /// Get Apple name data from the last sign-in attempt
    /// This is only available on the first sign-in, so we capture it before it's lost
    public func getAppleNameData() async -> (givenName: String?, familyName: String?)? {
        return lastAppleNameData
    }
    
    /// Get Apple email from the last sign-in attempt
    public func getAppleEmail() async -> String? {
        return lastAppleEmail
    }
    
    /// Sign in with Apple
    public func signInWithApple() async throws -> Session {
        print("🍎 AuthService - Starting Apple Sign-In...")
        isLoading = true
        errorMessage = nil
        
        do {
            let request = ASAuthorizationAppleIDProvider().createRequest()
            request.requestedScopes = [.fullName, .email]
            
            print("🍎 AuthService - Created Apple authorization request")
            
            let controller = ASAuthorizationController(authorizationRequests: [request])
            let coordinator = AppleSignInCoordinator()
            
            print("🍎 AuthService - Performing Apple authorization request...")
            let result = try await coordinator.performRequest(controller)
            print("🍎 AuthService - Apple authorization completed")
            
            guard let appleIDCredential = result.credential as? ASAuthorizationAppleIDCredential else {
                print("❌ AuthService - Failed to cast credential to ASAuthorizationAppleIDCredential")
                throw AuthError.authenticationError("Failed to get Apple ID credential")
            }
            
            guard let identityToken = appleIDCredential.identityToken else {
                print("❌ AuthService - Identity token is nil")
                throw AuthError.authenticationError("Failed to get Apple identity token")
            }
            
            guard let idTokenString = String(data: identityToken, encoding: .utf8) else {
                print("❌ AuthService - Failed to convert identity token to string")
                throw AuthError.authenticationError("Failed to convert Apple ID token to string")
            }
            
            print("🍎 AuthService - Got Apple ID token, signing in to Supabase...")
            print("   - User ID: \(appleIDCredential.user)")
            print("   - Email: \(appleIDCredential.email ?? "nil")")
            print("   - Full name available: \(appleIDCredential.fullName != nil)")
            
            // Capture Apple name and email data before it's lost (only available on first sign-in)
            if let fullName = appleIDCredential.fullName {
                let givenName = fullName.givenName
                let familyName = fullName.familyName
                lastAppleNameData = (givenName: givenName, familyName: familyName)
                print("🍎 AuthService - Captured Apple name: givenName=\(givenName ?? "nil"), familyName=\(familyName ?? "nil")")
            } else {
                lastAppleNameData = nil
            }
            
            // Capture email from Apple credential (available on first sign-in)
            if let email = appleIDCredential.email {
                lastAppleEmail = email
                print("🍎 AuthService - Captured Apple email: \(email)")
            } else {
                lastAppleEmail = nil
            }
            
            // Sign in to Supabase with Apple token
            let response = try await auth.signInWithIdToken(
                credentials: .init(
                    provider: .apple,
                    idToken: idTokenString
                )
            )
            
            print("✅ AuthService - Apple Sign-In successful")
            print("   - Supabase user ID: \(response.user.id)")
            print("   - Email: \(response.user.email ?? "nil")")
            
            // Apple only provides the user's full name on the first sign-in
            // Save it to user metadata if available
            if let fullName = appleIDCredential.fullName {
                let givenName = fullName.givenName ?? ""
                let familyName = fullName.familyName ?? ""
                let fullNameString = "\(givenName) \(familyName)".trimmingCharacters(in: .whitespaces)
                
                if !fullNameString.isEmpty {
                    print("🍎 AuthService - Saving full name to user metadata: \(fullNameString)")
                    do {
                        try await updateUserMetadata(
                            displayName: fullNameString,
                            firstName: givenName,
                            lastName: familyName
                        )
                        print("✅ AuthService - Successfully saved full name to metadata")
                    } catch {
                        print("⚠️ AuthService - Failed to save full name: \(error.localizedDescription)")
                        // Don't throw - this is not critical
                    }
                }
            }
            
            isLoading = false
            return response
        } catch {
            isLoading = false
            let errorDescription = error.localizedDescription
            errorMessage = errorDescription
            print("❌ AuthService - Apple Sign-In failed: \(errorDescription)")
            print("   - Error type: \(type(of: error))")
            if let nsError = error as NSError? {
                print("   - Error domain: \(nsError.domain)")
                print("   - Error code: \(nsError.code)")
                print("   - Error userInfo: \(nsError.userInfo)")
            }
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
                    return "Expired or Incorrect code"
                case "token_expired":
                    return "Expired or Incorrect code"
                case "conflict":
                    return "Account already exists with this email address."
                case "too_many_requests":
                    return "Too many requests. Please wait a moment before trying again."
                default:
                    // Check if message contains OTP-related errors
                    let lowercasedMessage = message.lowercased()
                    if lowercasedMessage.contains("token") && (lowercasedMessage.contains("expired") || lowercasedMessage.contains("invalid")) {
                        return "Expired or Incorrect code"
                    }
                    return message.isEmpty ? "Authentication failed. Please try again." : message
                }
            case .pkceGrantCodeExchange(message: let message, error: _, code: _):
                return message.isEmpty ? "Authentication failed. Please try again." : message
            case .implicitGrantRedirect(message: let message):
                return message.isEmpty ? "Authentication redirect failed. Please try again." : message
            @unknown default:
                return error.localizedDescription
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
    private var controller: ASAuthorizationController?
    
    func performRequest(_ controller: ASAuthorizationController) async throws -> ASAuthorization {
        print("🍎 AppleSignInCoordinator - Starting authorization request")
        // Retain the controller to prevent it from being deallocated
        self.controller = controller
        
        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            controller.delegate = self
            controller.presentationContextProvider = self
            
            print("🍎 AppleSignInCoordinator - Performing requests...")
            controller.performRequests()
        }
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        print("✅ AppleSignInCoordinator - Authorization completed successfully")
        continuation?.resume(returning: authorization)
        continuation = nil
        self.controller = nil
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        print("❌ AppleSignInCoordinator - Authorization failed: \(error.localizedDescription)")
        if let nsError = error as NSError? {
            print("   - Error domain: \(nsError.domain)")
            print("   - Error code: \(nsError.code)")
            print("   - Error userInfo: \(nsError.userInfo)")
        }
        continuation?.resume(throwing: error)
        continuation = nil
        self.controller = nil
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
