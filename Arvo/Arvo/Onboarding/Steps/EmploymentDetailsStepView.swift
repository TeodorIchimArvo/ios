//
//  EmploymentDetailsStepView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

struct EmploymentDetailsStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @StateObject private var countryService = CountryService.shared
    @State private var showStatusPicker: Bool = false
    @State private var showCountryPicker: Bool = false

    private var isEmployed: Bool {
        viewModel.userData.employmentStatus == "Employed"
    }

    private var isSelfEmployed: Bool {
        viewModel.userData.employmentStatus == "Self-employed" || viewModel.userData.employmentStatus == "Self Employed"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            // Employment status dropdown
            VStack(alignment: .leading, spacing: 6) {
                KYCFieldLabel(text: "Employment status")
                KYCDropdownButton(
                    value: viewModel.userData.employmentStatus,
                    placeholder: "Select Option"
                ) {
                    showStatusPicker = true
                }
            }

            // Conditional fields based on employment status
            if isEmployed {
                VStack(alignment: .leading, spacing: 6) {
                    KYCFieldLabel(text: "What is your employer's name?")
                    KYCTextInput(
                        text: Binding(
                            get: { viewModel.userData.employerName },
                            set: { viewModel.updateUserData(\.employerName, value: $0) }
                        ),
                        placeholder: "e.g. Tom Scares"
                    )
                }
            } else if isSelfEmployed {
                VStack(alignment: .leading, spacing: 6) {
                    KYCFieldLabel(text: "Provide entity name")
                    KYCTextInput(
                        text: Binding(
                            get: { viewModel.userData.employerName },
                            set: { viewModel.updateUserData(\.employerName, value: $0) }
                        ),
                        placeholder: "e.g. Tom Scares"
                    )
                }

                VStack(alignment: .leading, spacing: 6) {
                    KYCFieldLabel(text: "Country of registration")
                    KYCDropdownButton(
                        value: viewModel.userData.countryOfEmployment,
                        placeholder: "Select Option"
                    ) {
                        showCountryPicker = true
                    }
                }
            }

            // Error message
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.primaryOrange)
                    .padding(.top, 8)
            }
        }
        .sheet(isPresented: $showStatusPicker) {
            PickerSheet(
                items: DropdownOption.employmentStatusOptions,
                title: "Employment Status",
                isPresented: $showStatusPicker,
                onSelect: { option in
                    viewModel.updateUserData(\.employmentStatus, value: option.title)
                }
            )
        }
        .sheet(isPresented: $showCountryPicker) {
            if countryService.isLoading {
                ProgressView("Loading countries...")
                    .padding()
            } else {
                PickerSheet(
                    items: countryService.countries,
                    title: "Country of Registration",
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
}
