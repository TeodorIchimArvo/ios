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
    
    /// Fetch data with specific columns
    public func fetch<T: Decodable>(
        from table: String,
        columns: String,
        orderBy column: String? = nil,
        ascending: Bool = true,
        limit: Int? = nil
    ) async throws -> [T] {
        let baseQuery = client.from(table).select(columns)
        
        let response: [T]
        if let orderColumn = column, let limitValue = limit {
            response = try await baseQuery
                .order(orderColumn, ascending: ascending)
                .limit(limitValue)
                .execute()
                .value
        } else if let orderColumn = column {
            response = try await baseQuery
                .order(orderColumn, ascending: ascending)
                .execute()
                .value
        } else if let limitValue = limit {
            response = try await baseQuery
                .limit(limitValue)
                .execute()
                .value
        } else {
            response = try await baseQuery
                .execute()
                .value
        }
        
        return response
    }
    
    /// Fetch single record by ID
    public func fetchById<T: Decodable>(
        _ type: T.Type,
        from table: String,
        id: UUID
    ) async throws -> T? {
        let response: [T] = try await client
            .from(table)
            .select()
            .eq("id", value: id.uuidString)
            .execute()
            .value
        return response.first
    }
    
    /// Fetch records by user ID
    public func fetchByUserId<T: Decodable>(
        _ type: T.Type,
        from table: String,
        userId: UUID
    ) async throws -> [T] {
        let response: [T] = try await client
            .from(table)
            .select()
            .eq("user_id", value: userId.uuidString)
            .execute()
            .value
        return response
    }
    
    /// Upsert data (insert or update)
    public func upsert<T: Codable>(_ data: T, into table: String) async throws -> [T] {
        let response: [T] = try await client
            .from(table)
            .upsert(data)
            .execute()
            .value
        return response
    }
}

// MARK: - Country Model and Operations

/// Country model for database operations matching new schema
public struct Country: Decodable, Identifiable, Equatable {
    public let code: String
    public let nameEn: String
    public let phonePrefix: String
    
    public var id: String { code }
    
    public enum CodingKeys: String, CodingKey {
        case code
        case nameEn = "name_en"
        case phonePrefix = "phone_prefix"
    }
    
    public init(code: String, nameEn: String, phonePrefix: String) {
        self.code = code
        self.nameEn = nameEn
        self.phonePrefix = phonePrefix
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
    
    // MARK: - Profile Operations
    
    /// Fetch user profile by user ID
    func fetchProfile(userId: UUID) async throws -> Profile? {
        return try await fetchById(Profile.self, from: "profiles", id: userId)
    }
    
    /// Create or update user profile
    func upsertProfile(_ profile: Profile) async throws -> Profile {
        let response: [Profile] = try await upsert(profile, into: "profiles")
        return response.first!
    }
    
    // MARK: - Lookup Table Operations
    
    /// Fetch employment status options
    func fetchEmploymentStatuses() async throws -> [DictionaryValue] {
        return try await fetchDictionaryValues(for: "employment_status")
    }
    
    /// Fetch employment industry options
    func fetchEmploymentIndustries() async throws -> [DictionaryValue] {
        return try await fetchDictionaryValues(for: "employment_industry")
    }
    
    /// Fetch job title options
    func fetchJobTitles() async throws -> [DictionaryValue] {
        return try await fetchDictionaryValues(for: "job_title")
    }
    
    /// Fetch wealth source options
    func fetchWealthSources() async throws -> [DictionaryValue] {
        return try await fetchDictionaryValues(for: "wealth_source")
    }
    
    /// Fetch dictionary values for a specific dictionary type
    private func fetchDictionaryValues(for dictionaryType: String) async throws -> [DictionaryValue] {
        // First, get the dictionary UUID by name
        let dictionaryUUID = try await findDictionaryUUID(by: dictionaryType)
        guard let dictUUID = dictionaryUUID else {
            throw NSError(domain: "DatabaseService", code: 404, userInfo: [NSLocalizedDescriptionKey: "Dictionary type '\(dictionaryType)' not found"])
        }
        
        let response: [DictionaryValue] = try await client
            .from("dictionary_values")
            .select()
            .eq("dictionary_id", value: dictUUID.uuidString)
            .eq("is_deleted", value: false)
            .order("sort_order", ascending: true)
            .execute()
            .value
        return response
    }
    
    /// Find dictionary UUID by dictionary name
    private func findDictionaryUUID(by dictionaryName: String) async throws -> UUID? {
        let response: [Dictionary] = try await client
            .from("dictionaries")
            .select()
            .eq("name", value: dictionaryName)
            .execute()
            .value
        return response.first?.id
    }
    
    /// Find UUID by value in dictionary values
    func findDictionaryValueUUID(by value: String, in dictionaryType: String) async throws -> UUID? {
        // First, get the dictionary UUID by name
        let dictionaryUUID = try await findDictionaryUUID(by: dictionaryType)
        guard let dictUUID = dictionaryUUID else {
            throw NSError(domain: "DatabaseService", code: 404, userInfo: [NSLocalizedDescriptionKey: "Dictionary type '\(dictionaryType)' not found"])
        }
        
        let response: [DictionaryValue] = try await client
            .from("dictionary_values")
            .select()
            .eq("dictionary_id", value: dictUUID.uuidString)
            .eq("value", value: value)
            .eq("is_deleted", value: false)
            .execute()
            .value
        return response.first?.id
    }
    
    // MARK: - Property Operations
    
    /// Fetch all properties
    func fetchProperties() async throws -> [Property] {
        return try await fetch(
            from: "properties",
            orderBy: "created_at",
            ascending: false
        )
    }
    
    /// Fetch properties by status
    func fetchProperties(status: PropertyStatus) async throws -> [Property] {
        let response: [Property] = try await client
            .from("properties")
            .select()
            .eq("status", value: status.rawValue)
            .order("created_at", ascending: false)
            .execute()
            .value
        return response
    }
    
    /// Fetch property by ID
    func fetchProperty(id: UUID) async throws -> Property? {
        return try await fetchById(Property.self, from: "properties", id: id)
    }
    
    /// Fetch property images
    func fetchPropertyImages(propertyId: UUID) async throws -> [PropertyImage] {
        let response: [PropertyImage] = try await client
            .from("property_images")
            .select()
            .eq("property_id", value: propertyId.uuidString)
            .execute()
            .value
        return response.sorted { $0.createdAt < $1.createdAt }
    }
    
    /// Fetch property location
    func fetchPropertyLocation(propertyId: UUID) async throws -> PropertyLocation? {
        let response: [PropertyLocation] = try await client
            .from("property_locations")
            .select()
            .eq("property_id", value: propertyId.uuidString)
            .execute()
            .value
        return response.first
    }
    
    // MARK: - Wallet Operations
    
    /// Fetch user wallets
    func fetchWallets(userId: UUID) async throws -> [Wallet] {
        return try await fetchByUserId(Wallet.self, from: "wallets", userId: userId)
    }
    
    /// Create wallet for user
    func createWallet(userId: UUID, currency: String = "AED") async throws -> Wallet {
        let wallet = Wallet(
            id: UUID(),
            userId: userId,
            currency: currency,
            createdAt: Date()
        )
        let response: [Wallet] = try await insert(wallet, into: "wallets")
        return response.first!
    }
    
    // MARK: - Investment Operations
    
    /// Fetch user investments
    func fetchInvestments(userId: UUID) async throws -> [Investment] {
        return try await fetchByUserId(Investment.self, from: "investments", userId: userId)
    }
    
    /// Create investment
    func createInvestment(
        userId: UUID,
        propertyId: UUID,
        amountCents: Int64
    ) async throws -> Investment {
        let investment = Investment(
            id: UUID(),
            userId: userId,
            propertyId: propertyId,
            amountCents: amountCents,
            status: .pending,
            insertedAt: Date(),
            confirmedAt: nil
        )
        let response: [Investment] = try await insert(investment, into: "investments")
        return response.first!
    }
    
    // MARK: - Transaction Operations
    
    /// Fetch user transactions
    func fetchTransactions(userId: UUID) async throws -> [LedgerTransaction] {
        return try await fetchByUserId(LedgerTransaction.self, from: "ledger_txns", userId: userId)
    }
    
    /// Fetch wallet transactions
    func fetchWalletTransactions(walletId: UUID) async throws -> [LedgerTransaction] {
        let response: [LedgerTransaction] = try await client
            .from("ledger_txns")
            .select()
            .eq("wallet_id", value: walletId.uuidString)
            .execute()
            .value
        return response.sorted { $0.occurredAt > $1.occurredAt }
    }
    
    // MARK: - Favorites Operations
    
    /// Fetch user favorites
    func fetchFavorites(userId: UUID) async throws -> [UUID] {
        let response: [Favorite] = try await fetchByUserId(Favorite.self, from: "favorites", userId: userId)
        return response.map { $0.propertyId }
    }
    
    /// Add property to favorites
    func addToFavorites(userId: UUID, propertyId: UUID) async throws {
        let favorite = Favorite(
            userId: userId,
            propertyId: propertyId,
            createdAt: Date()
        )
        _ = try await insert(favorite, into: "favorites")
    }
    
    /// Remove property from favorites
    func removeFromFavorites(userId: UUID, propertyId: UUID) async throws {
        try await client
            .from("favorites")
            .delete()
            .eq("user_id", value: userId.uuidString)
            .eq("property_id", value: propertyId.uuidString)
            .execute()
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
            fallbackName: country.nameEn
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
