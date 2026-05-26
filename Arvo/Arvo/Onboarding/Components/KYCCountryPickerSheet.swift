//
//  KYCCountryPickerSheet.swift
//  Arvo
//
//  Searchable country picker backed by `GET /countries` (backendCountries).
//  Matches Figma — floating rounded card with transparent system backdrop
//  (iOS 26 liquid-glass compatible via `.presentationBackground(.clear)`).
//

import SwiftUI
import DesignSystem
import Networking

struct KYCCountryPickerSheet: View {
    let countries: [CountryListItem]
    let title: String
    @Binding var isPresented: Bool
    /// When true the sheet renders a right-aligned `+code` per row (looked up
    /// from `LocalDialCodes`) and lets the user search by dial code too.
    /// Off by default so existing KYC callers (citizenship, country of
    /// employment, country of registration) are unchanged.
    var showDialCode: Bool = false
    let onSelect: (CountryListItem) -> Void

    @State private var searchText: String = ""
    @FocusState private var searchFocused: Bool

    private var filteredCountries: [CountryListItem] {
        guard !searchText.isEmpty else { return countries }
        return countries.filter {
            if $0.countryName.localizedCaseInsensitiveContains(searchText) { return true }
            if $0.countryCode.localizedCaseInsensitiveContains(searchText) { return true }
            if showDialCode,
               let dial = LocalDialCodes.dialCode(for: $0.countryCode),
               dial.localizedCaseInsensitiveContains(searchText) {
                return true
            }
            return false
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(title)
                .font(.blinkerBold(size: 24))
                .foregroundColor(KYCColors.sand2)
                .padding(.horizontal, 24)
                .padding(.top, 24)

            searchField
                .padding(.horizontal, 20)

            if filteredCountries.isEmpty {
                VStack(spacing: 8) {
                    Text("No countries found")
                        .font(.blinker(size: 16))
                        .foregroundColor(KYCColors.sand5)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(filteredCountries) { country in
                            countryRow(country)
                        }
                    }
                    .padding(.bottom, 20)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .padding(.horizontal, 16)
        .padding(.vertical, 48)
        .presentationBackground(.clear)
        .presentationDragIndicator(.hidden)
    }

    // MARK: - Search field

    private var searchField: some View {
        HStack(spacing: 8) {
            TextField(
                "",
                text: $searchText,
                prompt: Text("Type").foregroundColor(KYCColors.sand5)
            )
            .font(.blinker(size: 16))
            .foregroundColor(.black)
            .focused($searchFocused)
            .tint(.primaryOrange)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.words)

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(KYCColors.sand5)
                        .frame(width: 24, height: 24)
                }
                .buttonStyle(.plain)
            } else {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16))
                    .foregroundColor(KYCColors.sand5)
                    .frame(width: 24, height: 24)
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 48)
        .background(KYCColors.cardFillMedium)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    searchFocused ? Color.primaryOrange : KYCColors.cardOutline1,
                    lineWidth: searchFocused ? 1.5 : 1
                )
        )
    }

    // MARK: - Row

    private func countryRow(_ country: CountryListItem) -> some View {
        Button {
            onSelect(country)
            isPresented = false
        } label: {
            HStack(spacing: 12) {
                circleFlag(code: country.countryCode)

                Text(country.countryName)
                    .font(.blinker(size: 16))
                    .foregroundColor(KYCColors.sand2)
                    .lineLimit(1)

                Spacer(minLength: 0)

                if showDialCode,
                   let dial = LocalDialCodes.dialCode(for: country.countryCode) {
                    Text(dial)
                        .font(.blinker(size: 16))
                        .foregroundColor(KYCColors.sand5)
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // Clips the emoji flag glyph into a circle so it renders as a round
    // chip in the list (emoji glyphs are ~rectangular 3:2).
    private func circleFlag(code: String) -> some View {
        ZStack {
            Circle()
                .fill(KYCColors.cardFillMedium)

            Text(kycFlagEmoji(for: code))
                .font(.system(size: 38))
                .scaleEffect(1.1)
        }
        .frame(width: 28, height: 28)
        .clipShape(Circle())
    }
}
