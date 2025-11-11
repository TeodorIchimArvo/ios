//
//  Networking.swift
//  Networking
//
//  Created by Konrad on 15.01.2025.
//

import Foundation

/// Main networking module for the Arvo app
/// Provides access to Supabase client, authentication, and database services
public struct Networking {
    public static let shared = Networking()
    
    /// Supabase client manager
    public let supabase = SupabaseClientManager.shared
    
    /// Authentication service
    public let auth = AuthService.shared
    
    /// Database service
    public let database = DatabaseService.shared
    
    /// Edge functions service
    public let edgeFunctions = EdgeFunctionsService.shared
    
    private init() {}
}
