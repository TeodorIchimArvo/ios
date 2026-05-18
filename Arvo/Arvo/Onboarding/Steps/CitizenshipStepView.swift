//
//  CitizenshipStepView.swift
//  Arvo
//
//  Created by Konrad on 30.03.2026.
//

import SwiftUI
import DesignSystem

struct CitizenshipStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @StateObject private var countryService = CountryService.shared
    @State private var showPrimaryPicker: Bool = false
    @State private var showSecondaryPicker: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            // Primary citizenship
            VStack(alignment: .leading, spacing: 6) {
                Text("Select your citizenship")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(KYCColors.sand5)

                citizenshipDropdown(
                    value: viewModel.userData.citizenships.first ?? "",
                    placeholder: "Select citizenship"
                ) {
                    showPrimaryPicker = true
                }

                // Error for restricted country
                if let first = viewModel.userData.citizenships.first,
                   countryService.isBlocked(countryName: first) {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.primaryOrange)
                        Text("We are unable to service investors from \(first) at this time.")
                            .font(.blinker(size: 13))
                            .foregroundColor(.primaryOrange)
                    }
                }
            }

            // Second citizenship (if added)
            if viewModel.userData.citizenships.count > 1 {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Select your 2nd citizenship")
                            .font(.blinkerSemiBold(size: 16))
                            .foregroundColor(KYCColors.sand5)

                        Spacer()

                        Button(action: {
                            withAnimation {
                                if viewModel.userData.citizenships.count > 1 {
                                    viewModel.userData.citizenships.removeLast()
                                }
                            }
                        }) {
                            HStack(spacing: 4) {
                                Text("Delete")
                                    .font(.blinkerSemiBold(size: 14))
                                    .foregroundColor(.primaryOrange)
                                Image(systemName: "trash")
                                    .font(.system(size: 12))
                                    .foregroundColor(.primaryOrange)
                            }
                        }
                    }

                    citizenshipDropdown(
                        value: viewModel.userData.citizenships.count > 1 ? viewModel.userData.citizenships[1] : "",
                        placeholder: "Select citizenship"
                    ) {
                        showSecondaryPicker = true
                    }

                    if viewModel.userData.citizenships.count > 1,
                       countryService.isBlocked(countryName: viewModel.userData.citizenships[1]) {
                        HStack(spacing: 4) {
                            Image(systemName: "exclamationmark.circle.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.primaryOrange)
                            Text("We are unable to service investors from \(viewModel.userData.citizenships[1]) at this time.")
                                .font(.blinker(size: 13))
                                .foregroundColor(.primaryOrange)
                        }
                    }
                }
            }

            // Add another citizenship button (small, 28px height)
            if viewModel.userData.citizenships.count < 2 {
                Button(action: {
                    withAnimation {
                        if viewModel.userData.citizenships.isEmpty {
                            viewModel.userData.citizenships.append("")
                        }
                        viewModel.userData.citizenships.append("")
                    }
                }) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                            .font(.system(size: 12, weight: .semibold))
                        Text("Add Another Citizenship")
                            .font(.blinkerSemiBold(size: 14))
                            .textCase(.uppercase)
                    }
                    .foregroundColor(KYCColors.sand2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .frame(height: 28)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(KYCColors.cardOutline1, lineWidth: 1)
                    )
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
        .sheet(isPresented: $showPrimaryPicker) {
            KYCCountryPickerSheet(
                countries: countryService.backendCountries,
                title: "Select your citizenship",
                isPresented: $showPrimaryPicker,
                onSelect: { country in
                    if viewModel.userData.citizenships.isEmpty {
                        viewModel.userData.citizenships.append(country.countryName)
                    } else {
                        viewModel.userData.citizenships[0] = country.countryName
                    }
                    viewModel.updateUserData(\.citizenship, value: country.countryName)
                }
            )
        }
        .sheet(isPresented: $showSecondaryPicker) {
            KYCCountryPickerSheet(
                countries: countryService.backendCountries,
                title: "Select your citizenship",
                isPresented: $showSecondaryPicker,
                onSelect: { country in
                    if viewModel.userData.citizenships.count > 1 {
                        viewModel.userData.citizenships[1] = country.countryName
                    }
                }
            )
        }
        .onAppear {
            if countryService.countries.isEmpty {
                Task { await countryService.loadCountries() }
            }
            if !countryService.backendCountriesLoaded {
                Task { await countryService.loadBackendCountries() }
            }
            if !countryService.blockedCountriesLoaded {
                Task { await countryService.loadBlockedCountries() }
            }
            if viewModel.userData.citizenships.isEmpty && !viewModel.userData.citizenship.isEmpty {
                viewModel.userData.citizenships = [viewModel.userData.citizenship]
            }
        }
    }

    // MARK: - Components

    private func citizenshipDropdown(value: String, placeholder: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if !value.isEmpty,
                   let code = lookupCountryCode(forName: value) {
                    Text(flagEmoji(for: code))
                        .font(.system(size: 20))
                } else {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 16))
                        .foregroundColor(KYCColors.sand5)
                        .frame(width: 20, height: 20)
                }

                Text(value.isEmpty ? placeholder : value)
                    .font(.blinker(size: 16))
                    .foregroundColor(value.isEmpty ? KYCColors.sand5 : .black)

                Spacer()

                Image(systemName: "chevron.down")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(KYCColors.sand5)
                    .frame(width: 20, height: 20)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(height: 44)
            .background(KYCColors.cardFillMedium)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(KYCColors.cardOutline1, lineWidth: 1)
            )
        }
    }

    /// Look up ISO code for a display name. Prefers the backend list; falls
    /// back to LocalizedCountry for phone-prefix consumers that still run off
    /// the Supabase source.
    private func lookupCountryCode(forName name: String) -> String? {
        if let code = countryService.backendCountries.first(where: { $0.countryName == name })?.countryCode {
            return code
        }
        return countryService.countries.first(where: { $0.name == name })?.country.code
    }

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
