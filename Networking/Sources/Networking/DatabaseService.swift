//
//  DatabaseService.swift
//  Networking
//
//  Created by Konrad on 15.01.2025.
//

import Foundation
import Supabase

/// Database service for handling database operations
@MainActor
public class DatabaseService: ObservableObject {
    public static let shared = DatabaseService()
    
    private let supabaseManager = SupabaseClientManager.shared
    private let client: SupabaseClient
    
    private init() {
        self.client = supabaseManager.client
    }
    
    // MARK: - Generic Database Operations
    
    /// Fetch all data from a table
    public func fetch<T: Decodable>(from table: String) async throws -> [T] {
        let response: [T] = try await client
            .from(table)
            .select()
            .execute()
            .value
        return response
    }
    
    /// Fetch data from a table with ordering
    public func fetch<T: Decodable>(
        from table: String,
        orderBy column: String,
        ascending: Bool = true
    ) async throws -> [T] {
        let response: [T] = try await client
            .from(table)
            .select()
            .order(column, ascending: ascending)
            .execute()
            .value
        return response
    }
    
    /// Fetch data from a table with ordering and limit
    public func fetch<T: Decodable>(
        from table: String,
        orderBy column: String,
        ascending: Bool = true,
        limit: Int
    ) async throws -> [T] {
        let response: [T] = try await client
            .from(table)
            .select()
            .order(column, ascending: ascending)
            .limit(limit)
            .execute()
            .value
        return response
    }
    
    /// Insert data into a table
    public func insert<T: Codable>(_ data: T, into table: String) async throws -> [T] {
        let response: [T] = try await client
            .from(table)
            .insert(data)
            .execute()
            .value
        return response
    }
    
    /// Update data in a table
    public func update<T: Codable>(
        _ data: T,
        in table: String,
        where column: String,
        equals value: String
    ) async throws -> [T] {
        let response: [T] = try await client
            .from(table)
            .update(data)
            .eq(column, value: value)
            .execute()
            .value
        return response
    }
    
    /// Delete data from a table
    public func delete(
        from table: String,
        where column: String,
        equals value: String
    ) async throws {
        try await client
            .from(table)
            .delete()
            .eq(column, value: value)
            .execute()
    }
}

// MARK: - Country Model and Operations

/// Country model for database operations
public struct Country: Decodable, Identifiable, Equatable {
    public let code: String
    public let name_en: String
    public let name_pl: String?
    public let name_uk: String?
    
    public var id: String { code }
    
    public init(code: String, name_en: String, name_pl: String? = nil, name_uk: String? = nil) {
        self.code = code
        self.name_en = name_en
        self.name_pl = name_pl
        self.name_uk = name_uk
    }
}

// MARK: - Country Service Extension

public extension DatabaseService {
    
    /// Fetch all countries from the database
    func fetchCountries() async throws -> [Country] {
        return try await fetch(
            from: "countries",
            orderBy: "name_en",
            ascending: true
        )
    }
    
    
    /// Fetch countries with localization support
    func fetchLocalizedCountries() async throws -> [LocalizedCountry] {
        let countries = try await fetchCountries()
        return countries.map { LocalizedCountry(country: $0) }
    }
}

// MARK: - Localized Country Model

/// Localized country model with device-based localization
public struct LocalizedCountry: Identifiable, Equatable {
    public let country: Country
    public let localizedName: String
    
    public var id: String { country.id }
    public var code: String { country.code }
    public var name: String { localizedName }
    
    public init(country: Country, locale: Locale = .current) {
        self.country = country
        self.localizedName = Self.localizedCountryName(
            code: country.code,
            locale: locale,
            fallbackName: country.name_en
        )
    }
    
    /// Get localized country name with fallback
    public static func localizedCountryName(
        code: String,
        locale: Locale = .current,
        fallbackName: String? = nil
    ) -> String {
        // Try to get localized name from system
        if let localizedName = locale.localizedString(forRegionCode: code),
           !localizedName.isEmpty && localizedName != code {
            return localizedName
        }
        
        // Fallback to provided name or code
        return fallbackName ?? code
    }
}

// MARK: - Usage Examples

/*
// Example usage in your app:

// Fetch all countries
Task {
    do {
        let countries = try await DatabaseService.shared.fetchCountries()
        print("Fetched \(countries.count) countries")
    } catch {
        print("Failed to fetch countries:", error)
    }
}

// Fetch localized countries
Task {
    do {
        let localizedCountries = try await DatabaseService.shared.fetchLocalizedCountries()
        let sorted = localizedCountries.sorted { $0.name < $1.name }
        // Use sorted countries in your UI
    } catch {
        print("Failed to fetch localized countries:", error)
    }
}

// Generic database operations
Task {
    do {
        // Fetch users
        let users: [User] = try await DatabaseService.shared.fetch(
            from: "users",
            orderBy: "created_at",
            ascending: false,
            limit: 10
        )
        
        // Insert new user
        let newUser = User(name: "John", email: "john@example.com")
        let insertedUsers: [User] = try await DatabaseService.shared.insert(
            newUser,
            into: "users"
        )
        
        // Update user
        let updatedUser = User(name: "John Updated", email: "john@example.com")
        let updatedUsers: [User] = try await DatabaseService.shared.update(
            updatedUser,
            in: "users",
            where: "email",
            equals: "john@example.com"
        )
        
        // Delete user
        try await DatabaseService.shared.delete(
            from: "users",
            where: "email",
            equals: "john@example.com"
        )
        
        // Call stored procedure
        let result: [String: Any] = try await DatabaseService.shared.call(
            function: "get_user_stats",
            parameters: ["user_id": "123"]
        )
        
    } catch {
        print("Database operation failed:", error)
    }
}
*/
