//
//  EmployerAddressStepView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

struct EmployerAddressStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @StateObject private var countryService = CountryService.shared
    @State private var showCountryPicker: Bool = false
    
    var body: some View {
        VStack(spacing: 20) {            
            // Country of employment
            VStack(alignment: .leading, spacing: 8) {
                Text("Country of employment")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundColor(.black)
                
                Button(action: {
                    showCountryPicker = true
                }) {
                    HStack {
                        if !viewModel.userData.countryOfEmployment.isEmpty {
                            // Get flag from selected country - try exact match first, then case-insensitive
                            if let selectedCountry = countryService.countries.first(where: { $0.name == viewModel.userData.countryOfEmployment }) ?? 
                                countryService.countries.first(where: { $0.name.localizedCaseInsensitiveContains(viewModel.userData.countryOfEmployment) || viewModel.userData.countryOfEmployment.localizedCaseInsensitiveContains($0.name) }) {
                                // Generate flag emoji from country code
                                Text(flagEmoji(for: selectedCountry.country.code))
                                    .font(.blinker(size: 16))
                            }
                        }
                        
                        Text(viewModel.userData.countryOfEmployment.isEmpty ? "Select Option" : viewModel.userData.countryOfEmployment)
                            .font(.blinker(size: 16))
                            .foregroundColor(viewModel.userData.countryOfEmployment.isEmpty ? .gray : .black)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.down")
                            .font(.blinkerSemiBold(size: 12))
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.filterBorderGray, lineWidth: 1)
                    )
                }
            }
            
            // Street address
            VStack(alignment: .leading, spacing: 8) {
                Text("Street address")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundColor(.black)
                
                TextInput(
                    text: Binding(
                        get: { viewModel.userData.employerAddress },
                        set: { viewModel.updateUserData(\.employerAddress, value: $0) }
                    ),
                    placeholder: "e.g, Parkway Residence"
                )
            }
            
            // Apartment/Floor/Unit
            VStack(alignment: .leading, spacing: 8) {
                Text("Apartment/Floor/Unit")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundColor(.black)
                
                TextInput(
                    text: Binding(
                        get: { "" }, // This would be a separate field in a real implementation
                        set: { _ in }
                    ),
                    placeholder: "e.g. Apt 5B"
                )
            }
            
            // Error message
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.primaryOrange)
                    .padding(.top, 8)
            }
        }
        .sheet(isPresented: $showCountryPicker) {
            if countryService.isLoading {
                ProgressView("Loading countries...")
                    .padding()
            } else {
                PickerSheet(
                    items: countryService.countries,
                    title: "Country of Employment",
                    isPresented: $showCountryPicker,
                    onSelect: { country in
                        viewModel.updateUserData(\.countryOfEmployment, value: country.name)
                    }
                )
            }
        }
        .onAppear {
            if countryService.countries.isEmpty {
                Task {
                    await countryService.loadCountries()
                }
            }
        }
    }
    
    // MARK: - Helper Functions
    /// Get flag emoji from country code
    private func flagEmoji(for countryCode: String) -> String {
        let base: UInt32 = 127397
        var result = ""
        for scalar in countryCode.uppercased().unicodeScalars {
            if let emojiScalar = UnicodeScalar(base + scalar.value) {
                result += String(Character(emojiScalar))
            }
        }
        return result.isEmpty ? "🏳️" : result
    }
}

