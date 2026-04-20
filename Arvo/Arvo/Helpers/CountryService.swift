//
//  CountryService.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import Foundation
import Networking
import SwiftUI

/// Service for managing countries in the app
@MainActor
public class CountryService: ObservableObject {
    public static let shared = CountryService()
    
    @Published public var countries: [LocalizedCountry] = []
    @Published public var isLoading: Bool = false
    @Published public var errorMessage: String?
    @Published public var blockedCountryCodes: Set<String> = []
    @Published public var blockedCountriesLoaded: Bool = false
    @Published public var backendCountries: [CountryListItem] = []
    @Published public var backendCountriesLoaded: Bool = false

    private let databaseService = DatabaseService.shared
    private let edgeFunctionsService = EdgeFunctionsService.shared

    /// Offline/error fallback used when `/kyc/blocked-countries` can't be reached.
    /// Matches the known-sanctioned countries the backend enforces with
    /// 422 CITIZENSHIP_BLOCKED so the user at least sees a warning pre-submit
    /// instead of filling out the whole form first.
    private static let fallbackBlockedCountryCodes: Set<String> = ["IR", "KP", "SY", "CU"]

    private init() {
        Task {
            await loadCountries()
        }
    }
    
    /// Load countries from the database
    public func loadCountries() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchedCountries = try await databaseService.fetchLocalizedCountries()
            countries = fetchedCountries.sorted { $0.name < $1.name }
            isLoading = false
        } catch {
            errorMessage = "Failed to load countries: \(error.localizedDescription)"
            isLoading = false
        }
    }
    
    /// Get country by code
    public func getCountry(by code: String) -> LocalizedCountry? {
        return countries.first { $0.code == code }
    }
    
    /// Get country name by code
    public func getCountryName(by code: String) -> String {
        return getCountry(by: code)?.name ?? code
    }
    
    /// Refresh countries from database
    public func refresh() async {
        await loadCountries()
    }

    /// Fetch the server-authoritative list of countries we cannot service.
    /// Used to warn the user before they submit pre-screening — the backend
    /// still gates with 422 CITIZENSHIP_BLOCKED. Falls back to a hardcoded
    /// sanctioned list on failure so the user isn't let through only to be
    /// rejected after filling the whole form.
    public func loadBlockedCountries() async {
        do {
            let blocked = try await edgeFunctionsService.getKycBlockedCountries()
            blockedCountryCodes = Set(blocked.map { $0.countryCode.uppercased() })
        } catch {
            print("⚠️ Failed to load blocked countries, using fallback list: \(error.localizedDescription)")
            blockedCountryCodes = Self.fallbackBlockedCountryCodes
        }
        blockedCountriesLoaded = true
    }

    public func isBlocked(countryName: String) -> Bool {
        // Prefer backend countries as the name→code source of truth; fall back
        // to LocalizedCountry when only that's loaded.
        if let code = backendCountries.first(where: { $0.countryName == countryName })?.countryCode {
            return blockedCountryCodes.contains(code.uppercased())
        }
        guard let code = countries.first(where: { $0.name == countryName })?.code else {
            return false
        }
        return blockedCountryCodes.contains(code.uppercased())
    }

    /// Load the full country list from the backend for nationality/residency pickers.
    /// Separate from `countries` (LocalizedCountry) which is used for phone prefixes.
    public func loadBackendCountries() async {
        do {
            let items = try await edgeFunctionsService.getCountries()
            backendCountries = items.sorted { $0.countryName < $1.countryName }
        } catch {
            print("⚠️ Failed to load backend countries: \(error.localizedDescription)")
            backendCountries = []
        }
        backendCountriesLoaded = true
    }
}

// MARK: - Country Selection Helper

/// Helper for country selection in forms
public struct CountrySelectionHelper {
    
    /// Get countries for dropdown/picker
    @MainActor
    public static func getCountriesForSelection() -> [DropdownOption] {
        return CountryService.shared.countries.map { country in
            DropdownOption(title: country.name, value: country.code)
        }
    }
    
    /// Get countries with custom sorting
    @MainActor
    public static func getCountriesForSelection(
        sortedBy: CountrySortOption = .name,
        ascending: Bool = true
    ) -> [DropdownOption] {
        let countries = CountryService.shared.countries
        
        let sortedCountries: [LocalizedCountry]
        switch sortedBy {
        case .name:
            sortedCountries = ascending ? 
                countries.sorted { $0.name < $1.name } :
                countries.sorted { $0.name > $1.name }
        case .code:
            sortedCountries = ascending ?
                countries.sorted { $0.code < $1.code } :
                countries.sorted { $0.code > $1.code }
        }
        
        return sortedCountries.map { country in
            DropdownOption(title: country.name, value: country.code)
        }
    }
}

// MARK: - Country Sort Options

public enum CountrySortOption {
    case name
    case code
}

// MARK: - Usage Examples

/*
// In your SwiftUI view:

struct CountryPickerView: View {
    @StateObject private var countryService = CountryService.shared
    @State private var selectedCountry: String = ""
    
    var body: some View {
        VStack {
            if countryService.isLoading {
                ProgressView("Loading countries...")
            } else if let errorMessage = countryService.errorMessage {
                Text("Error: \(errorMessage)")
                    .foregroundColor(.red)
            } else {
                Picker("Country", selection: $selectedCountry) {
                    ForEach(countryService.countries, id: \.code) { country in
                        Text(country.name).tag(country.code)
                    }
                }
                .pickerStyle(.menu)
            }
        }
        .onAppear {
            Task {
                await countryService.loadCountries()
            }
        }
    }
}

// In your onboarding view model:

class OnboardingViewModel: ObservableObject {
    private let countryService = CountryService.shared
    
    func getCountryOptions() -> [DropdownOption] {
        return CountrySelectionHelper.getCountriesForSelection()
    }
    
    func getCountryName(for code: String) -> String {
        return countryService.getCountryName(by: code)
    }
}
*/
