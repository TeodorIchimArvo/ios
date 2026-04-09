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
        guard !viewModel.userData.countryOfEmployment.isEmpty else { return nil }
        if let country = countryService.countries.first(where: { $0.name == viewModel.userData.countryOfEmployment })
            ?? countryService.countries.first(where: {
                $0.name.localizedCaseInsensitiveContains(viewModel.userData.countryOfEmployment)
            }) {
            return kycFlagEmoji(for: country.country.code)
        }
        return nil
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
                Task { await countryService.loadCountries() }
            }
        }
    }
}
