//
//  CountryPickerSheet.swift
//  Arvo
//

import Networking
import SwiftUI

struct CountryPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedCountry: String
    let countries: [LocalizedCountry]
    @State private var searchText: String = ""

    var filteredCountries: [LocalizedCountry] {
        searchText.isEmpty
            ? countries
            : countries.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationView {
            List {
                ForEach(filteredCountries, id: \.code) { country in
                    Button(action: {
                        selectedCountry = country.code
                        dismiss()
                    }) {
                        HStack {
                            Text(country.name)
                                .font(.system(size: 16, weight: .regular))
                                .foregroundColor(.black)
                            Spacer()
                            if country.code == selectedCountry {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.primaryOrange)
                            }
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search countries")
            .navigationTitle("Country/Region")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
