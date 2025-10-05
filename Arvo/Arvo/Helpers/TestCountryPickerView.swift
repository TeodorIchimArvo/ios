//
//  TestCountryPickerView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem
import Networking

/// Test country picker view for debugging
struct TestCountryPickerView: View {
    @StateObject private var countryService = CountryService.shared
    @State private var selectedCountry: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    
    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 8) {
                Text("Test Country Picker")
                    .font(.title2)
                    .fontWeight(.bold)
                
                // Environment indicator
                HStack {
                    Image(systemName: "server.rack")
                        .foregroundColor(.orange)
                    Text("Environment: \(SupabaseConfig.shared.environment.displayName)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(8)
            }
            
            if countryService.isLoading {
                ProgressView("Loading countries...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let errorMessage = countryService.errorMessage {
                VStack(spacing: 12) {
                    Text("Error loading countries:")
                        .font(.headline)
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                    
                    PrimaryButton(
                        title: "Retry",
                        style: .secondary,
                        action: {
                            Task {
                                await countryService.refresh()
                            }
                        }
                    )
                }
                .padding()
            } else {
                VStack(spacing: 16) {
                    // Country Picker
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Select Country:")
                            .font(.headline)
                        
                        Picker("Country", selection: $selectedCountry) {
                            Text("Select a country")
                                .tag("")
                            
                            ForEach(countryService.countries, id: \.code) { country in
                                Text(country.name)
                                    .tag(country.code)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color.filterLightGray)
                        .cornerRadius(8)
                    }
                    
                    // Selected Country Info
                    if !selectedCountry.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Selected Country:")
                                .font(.headline)
                            
                            if let country = countryService.getCountry(by: selectedCountry) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Name: \(country.name)")
                                    Text("Code: \(country.code)")
                                    Text("Original Name: \(country.country.name_en)")
                                }
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding()
                                .background(Color.filterLightGray)
                                .cornerRadius(8)
                            }
                        }
                    }
                    
                    // Test Buttons
                    VStack(spacing: 12) {
                        PrimaryButton(
                            title: "Refresh Countries",
                            style: .secondary,
                            action: {
                                Task {
                                    await countryService.refresh()
                                }
                            }
                        )
                        
                        PrimaryButton(
                            title: "Test Database Connection",
                            style: .secondary,
                            action: {
                                testDatabaseConnection()
                            }
                        )
                        
                        if !selectedCountry.isEmpty {
                            PrimaryButton(
                                title: "Clear Selection",
                                style: .secondary,
                                action: {
                                    selectedCountry = ""
                                }
                            )
                        }
                    }
                }
            }
        }
        .padding()
        .onAppear {
            Task {
                await countryService.loadCountries()
            }
        }
    }
    
    private func testDatabaseConnection() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let countries = try await Networking.shared.database.fetchCountries()
                print("✅ Database connection successful! Fetched \(countries.count) countries")
                isLoading = false
            } catch {
                errorMessage = "Database connection failed: \(error.localizedDescription)"
                isLoading = false
            }
        }
    }
}
