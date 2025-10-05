//
//  GoogleSignInHelper.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import Foundation
import GoogleSignIn
import Supabase
import Networking
import UIKit

/// Helper class for Google Sign-In integration
@MainActor
public class GoogleSignInHelper: ObservableObject {
    public static let shared = GoogleSignInHelper()
    
    private let authService = AuthService.shared
    
    private init() {}
    
    /// Initialize Google Sign-In with configuration
    public func configure() {
        guard let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
              let plist = NSDictionary(contentsOfFile: path),
              let clientID = plist["CLIENT_ID"] as? String else {
            print("⚠️ GoogleService-Info.plist not found or CLIENT_ID missing")
            return
        }
        
        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: clientID)
    }
    
    /// Sign in with Google and authenticate with Supabase
    public func signIn() async throws -> Session {
        // Get the presenting view controller
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first,
              let presentingViewController = window.rootViewController else {
            throw AuthError.configurationError("Could not find presenting view controller")
        }
        
        // Sign in with Google
        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: presentingViewController)
        
        guard let idToken = result.user.idToken?.tokenString else {
            throw AuthError.authenticationError("Failed to get Google ID token")
        }
        
        // Sign in to Supabase with Google token
        return try await authService.signInWithGoogleToken(idToken)
    }
    
    /// Check if user is signed in with Google
    public var isSignedIn: Bool {
        return GIDSignIn.sharedInstance.currentUser != nil
    }
    
    /// Get current Google user
    public var currentUser: GIDGoogleUser? {
        return GIDSignIn.sharedInstance.currentUser
    }
    
    /// Sign out from Google
    public func signOut() {
        GIDSignIn.sharedInstance.signOut()
    }
}
