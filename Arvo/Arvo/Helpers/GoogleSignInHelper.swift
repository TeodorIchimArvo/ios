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
    
    /// Sign in with Google using Supabase OAuth flow
    public func signIn() async throws -> Session {
        // Use Supabase's built-in OAuth flow instead of Google Sign-In SDK
        return try await authService.signInWithOAuth(provider: .google)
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
