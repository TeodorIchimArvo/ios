//
//  SupabaseClient.swift
//  Networking
//
//  Created by Konrad on 15.01.2025.
//

import Foundation
import Supabase
import Auth
import Realtime
import Storage
import Functions
import PostgREST

/// Main Supabase client manager for the Arvo app
@MainActor
public class SupabaseClientManager: ObservableObject {
    public static let shared = SupabaseClientManager()
    
    public let client: SupabaseClient
    public let auth: AuthClient
    public let realtime: RealtimeClientV2
    public let storage: SupabaseStorageClient
    public let functions: FunctionsClient
    // Database access is now handled through client methods
    
    private init() {
        // Initialize Supabase client with basic configuration
        // Session persistence is handled automatically by the SDK
        self.client = SupabaseClient(
            supabaseURL: URL(string: SupabaseConfig.shared.supabaseURL)!,
            supabaseKey: SupabaseConfig.shared.supabaseAnonKey
        )
        
        // Initialize individual clients
        self.auth = client.auth
        self.realtime = client.realtimeV2
        self.storage = client.storage
        self.functions = client.functions
        
        // Log initial auth state
        print("🔐 Supabase Client initialized")
        print("   - Current user: \(auth.currentUser?.email ?? "None")")
        print("   - Is authenticated: \(isAuthenticated)")
    }
    
    /// Sign out the current user
    public func signOut() async throws {
        print("🚪 SupabaseClientManager - Starting sign out...")
        try await auth.signOut()
        print("✅ SupabaseClientManager - Sign out successful")
    }
    
    /// Get the current user session (async)
    public func getCurrentUser() async throws -> Auth.User? {
        return try await auth.user()
    }
    
    /// Check if user is authenticated (async)
    public func isUserAuthenticated() async throws -> Bool {
        let user = try await auth.user()
        return user != nil && user.isAnonymous == false
    }
    
    /// Get the current user session (synchronous - for instant access)
    public var currentUser: Auth.User? {
        return auth.currentUser
    }
    
    /// Check if user is authenticated (synchronous - for instant access)
    public var isAuthenticated: Bool {
        return auth.currentUser != nil && auth.currentUser?.isAnonymous == false
    }
}

/// Configuration for Supabase with environment-specific settings
public struct SupabaseConfig {
    public static let shared = SupabaseConfig()
    
    // MARK: - Supabase Configuration
    public let supabaseURL: String
    public let supabaseAnonKey: String
    public let backendCoreURL: String
    public let environment: Environment
    
    public enum Environment: String, CaseIterable {
        case development = "Development"
        case production = "Production"
        
        public var displayName: String {
            return self.rawValue
        }
    }
    
    private init() {
        // Load configuration from Info.plist
        guard let path = Bundle.main.path(forResource: "SupabaseConfig", ofType: "plist"),
              let plist = NSDictionary(contentsOfFile: path) else {
            fatalError("SupabaseConfig.plist not found. Please create it with your Supabase configuration.")
        }
        
        // Determine environment based on build configuration
//        #if DEBUG
        let env: Environment = .development
        guard let url = plist["DEV_SUPABASE_URL"] as? String,
              let key = plist["DEV_SUPABASE_PUBLISHABLE_KEY"] as? String else {
            fatalError("DEV_SUPABASE_URL and DEV_SUPABASE_ANON_KEY must be set in SupabaseConfig.plist for DEBUG builds")
        }
        let backendKey = "DEV_BACKEND_CORE_URL"
//        #else
//        let env: Environment = .production
//        guard let url = plist["PROD_SUPABASE_URL"] as? String,
//              let key = plist["PROD_SUPABASE_PUBLISHABLE_KEY"] as? String else {
//            fatalError("PROD_SUPABASE_URL and PROD_SUPABASE_ANON_KEY must be set in SupabaseConfig.plist for RELEASE builds")
//        }
//        let backendKey = "PROD_BACKEND_CORE_URL"
//        #endif

        self.environment = env
        self.supabaseURL = url
        self.supabaseAnonKey = key
        self.backendCoreURL = (plist[backendKey] as? String) ?? ""

        // Log environment for debugging
        print("🔧 Supabase initialized with \(environment.displayName) environment")
        print("🔗 Supabase URL: \(url)")
        print("🔗 Backend Core URL: \(backendCoreURL)")
    }
}


/// Custom auth errors
public enum AuthError: Error, LocalizedError {
    case storageError(String)
    case configurationError(String)
    case networkError(String)
    case authenticationError(String)
    
    public var errorDescription: String? {
        switch self {
        case .storageError(let message):
            return "Storage Error: \(message)"
        case .configurationError(let message):
            return "Configuration Error: \(message)"
        case .networkError(let message):
            return "Network Error: \(message)"
        case .authenticationError(let message):
            return "Authentication Error: \(message)"
        }
    }
}
