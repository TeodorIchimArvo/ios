//
//  PhoneNumberInput.swift
//  DesignSystem
//
//  Created by Konrad on 01.09.2025.
//

import SwiftUI

// MARK: - Phone Number Input Component
public struct PhoneNumberInput: View {
    @Binding private var phoneNumber: String
    @State private var showCountryPicker: Bool = false
    @State private var selectedCountry: Country
    @FocusState private var isFocused: Bool
    
    private let phonePlaceholder: String
    private let countryPickerTitle: String
    private let doneButtonText: String
    private let chevronDownIcon: String
    private let onPhoneChange: ((String) -> Void)?
    
    public init(
        phoneNumber: Binding<String>,
        phonePlaceholder: String,
        countryPickerTitle: String,
        doneButtonText: String,
        defaultCountry: Country,
        chevronDownIcon: String = "chevron.down",
        onPhoneChange: ((String) -> Void)? = nil
    ) {
        self._phoneNumber = phoneNumber
        self.phonePlaceholder = phonePlaceholder
        self.countryPickerTitle = countryPickerTitle
        self.doneButtonText = doneButtonText
        self._selectedCountry = State(initialValue: defaultCountry)
        self.chevronDownIcon = chevronDownIcon
        self.onPhoneChange = onPhoneChange
    }
    
    public var body: some View {
        HStack(spacing: 0) {
            Button(action: {
                showCountryPicker.toggle()
            }) {
                HStack(spacing: 8) {
                    Text(selectedCountry.flag)
                        .font(.system(size: 16))
                    
                    Text(selectedCountry.phoneCode)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(.black)
                    
                    Image(systemName: chevronDownIcon)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.black)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(Color.white)
            
            Rectangle()
                .fill(Color(.filterBorderGray))
                .frame(width: 1)
                .padding(.vertical, 8)
            
            TextField(phonePlaceholder, text: $phoneNumber)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(.black)
                .keyboardType(.phonePad)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.white)
                .focused($isFocused)
                .onChange(of: phoneNumber) { _, newValue in
                    onPhoneChange?(newValue)
                }
        }
        .background(Color.white)
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(borderColor, lineWidth: borderWidth)
        )
        .sheet(isPresented: $showCountryPicker) {
            countryPickerView
        }
    }
    
    private var borderColor: Color {
        if isFocused {
            return Color(.primaryOrange)
        } else {
            return Color(.filterBorderGray)
        }
    }
    
    private var borderWidth: CGFloat {
        if isFocused {
            return 2
        } else {
            return 1
        }
    }
    
    private var countryPickerView: some View {
        NavigationView {
            List {
                ForEach(sampleCountries, id: \.id) { country in
                    Button(action: {
                        selectedCountry = country
                        showCountryPicker = false
                    }) {
                        HStack {
                            Text(country.flag)
                                .font(.system(size: 20))
                            
                            Text(country.name)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(.primary)
                            
                            Spacer()
                            
                            Text(country.phoneCode)
                                .font(.system(size: 16, weight: .regular))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .navigationTitle(countryPickerTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(doneButtonText) {
                        showCountryPicker = false
                    }
                }
            }
        }
    }
    
    private var sampleCountries: [Country] {
        Country.sampleCountries
    }
}
