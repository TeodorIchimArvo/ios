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
    @State private var apartmentUnit: String = ""

    private var selectedCountryFlag: String? {
        guard !viewModel.userData.countryOfEmployment.isEmpty,
              let code = lookupCountryCode(forName: viewModel.userData.countryOfEmployment) else {
            return nil
        }
        return kycFlagEmoji(for: code)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            // Country
            VStack(alignment: .leading, spacing: 6) {
                KYCFieldLabel(text: "Country of employment")
                KYCDropdownButton(
                    value: viewModel.userData.countryOfEmployment,
                    placeholder: "Select Option",
                    leadingFlag: selectedCountryFlag
                ) {
                    showCountryPicker = true
                }
            }

            // Street address
            VStack(alignment: .leading, spacing: 6) {
                KYCFieldLabel(text: "Street address")
                KYCTextInput(
                    text: Binding(
                        get: { viewModel.userData.employerAddress },
                        set: { viewModel.updateUserData(\.employerAddress, value: $0) }
                    ),
                    placeholder: "e.g. Parkway Residence"
                )
            }

            // Apartment/Floor/Unit
            VStack(alignment: .leading, spacing: 6) {
                KYCFieldLabel(text: "Apartment/Floor/Unit")
                KYCTextInput(text: $apartmentUnit, placeholder: "e.g. Apt 5B")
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
            KYCCountryPickerSheet(
                countries: countryService.backendCountries,
                title: "Country of Employment",
                isPresented: $showCountryPicker,
                onSelect: { country in
                    viewModel.updateUserData(\.countryOfEmployment, value: country.countryName)
                }
            )
        }
        .onAppear {
            if !countryService.backendCountriesLoaded {
                Task { await countryService.loadBackendCountries() }
            }
        }
    }

    /// Resolve ISO code for a stored country name. Backend list wins; falls
    /// back to LocalizedCountry for legacy data persisted before the KYC
    /// pickers were unified.
    private func lookupCountryCode(forName name: String) -> String? {
        if let code = countryService.backendCountries.first(where: { $0.countryName == name })?.countryCode {
            return code
        }
        return countryService.countries.first(where: { $0.name == name })?.country.code
    }
}
