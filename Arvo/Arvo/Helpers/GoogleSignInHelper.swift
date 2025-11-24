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
    /// According to Supabase docs, we need both iOS client ID and web client ID
    public func configure() {
        guard let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"),
              let plist = NSDictionary(contentsOfFile: path),
              let iosClientID = plist["CLIENT_ID"] as? String else {
            print("⚠️ GoogleService-Info.plist not found or CLIENT_ID missing")
            return
        }
        
        // For Supabase, we need to use the iOS client ID for native sign-in
        // The web client ID should be configured in Supabase dashboard
        // According to Supabase docs: "Add web client ID and iOS client ID from step 1 in the Google provider on the Supabase Dashboard, under Client IDs, separated by a comma"
        GIDSignIn.sharedInstance.configuration = GIDConfiguration(clientID: iosClientID)
        print("✅ GoogleSignInHelper - Configured with iOS Client ID: \(iosClientID)")
    }
    
    /// Sign in with Google using native Google Sign-In SDK
    /// This follows Supabase's recommended approach for iOS apps
    public func signIn() async throws -> Session {
        // Get the root view controller from the current window scene
        guard let windowScene = await UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            throw NSError(domain: "GoogleSignInHelper", code: -1, userInfo: [NSLocalizedDescriptionKey: "No presenting view controller found"])
        }
        
        // Use native Google Sign-In SDK
        let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController)
        
        guard let idToken = result.user.idToken?.tokenString else {
            throw NSError(domain: "GoogleSignInHelper", code: -1, userInfo: [NSLocalizedDescriptionKey: "No idToken found"])
        }
        
        let accessToken = result.user.accessToken.tokenString
        
        print("✅ GoogleSignInHelper - Got Google tokens, signing in to Supabase...")
        print("   - User ID: \(result.user.userID ?? "nil")")
        print("   - Email: \(result.user.profile?.email ?? "nil")")
        
        // Sign in to Supabase with the ID token and access token
        return try await authService.signInWithGoogleToken(idToken: idToken, accessToken: accessToken)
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
