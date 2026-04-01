//
//  AddCardView.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import DesignSystem
import Networking
import SwiftUI

struct AddCardView: View {
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focusedField: Field?
    
    // Form State
    @State private var cardholderName: String = ""
    @State private var cardNumber: String = ""
    @State private var selectedCountry: String = "AE" // UAE code
    @State private var expiryDate: String = ""
    @State private var cvv: String = ""
    @State private var showCountryPicker: Bool = false
    
    // Validation State
    @State private var cardholderNameError: String? = nil
    @State private var cardNumberError: String? = nil
    @State private var expiryDateError: String? = nil
    @State private var cvvError: String? = nil
    
    @StateObject private var countryService = CountryService.shared
    private let repository = WalletRepository.shared

    private enum Field: Hashable {
        case cardholderName
        case cardNumber
        case expiryDate
        case cvv
    }
    
    var body: some View {
        VStack(spacing: 0) {
            addCardHeader

            VStack(spacing: 0) {
                formCardSection
                Spacer()
                bottomButtonsSection
            }
            .background(Color.white)
            .cornerRadius(20)
            .padding(12)
        }
        .background(Color(hex: "#F4F4F1"))
        .navigationBarHidden(true)
        .sheet(isPresented: $showCountryPicker) {
            CountryPickerSheet(selectedCountry: $selectedCountry, countries: countryService.countries)
        }
    }
    
    private var bottomButtonsSection: some View {
        VStack(spacing: 12) {
            PrimaryButton(
                title: "Add Card",
                style: .primary,
                state: isFormValid ? .normal : .disabled,
                widthMode: .fullWidth,
                action: {
                    handleAddCard()
                })
            PrimaryButton(
                title: "Cancel",
                style: .secondary,
                widthMode: .fullWidth,
                action: {
                    dismiss()
                })
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 16)
    }
    
    private var addCardHeader: some View {
        HStack {
            CircledButton(type: .back) {
                dismiss()
            }
            Spacer()
            Text("Add a Card")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.buttonDarkGray)
            Spacer()
            Color.clear.frame(width: 40, height: 40)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 8)
    }

    // MARK: - UI Sections
    
    private var formCardSection: some View {
        VStack(spacing: 0) {
            cardholderNameField
            cardNumberField
            countryExpiryAndCvvField
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 20)
    }
    
    // MARK: - Fields
    
    private var cardholderNameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Cardholder Name")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.sand6)

                TextField("", text: $cardholderName)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(Color.sand5)
                    .focused($focusedField, equals: .cardholderName)
                    .onChange(of: cardholderName) { _, newValue in
                        if newValue.count > 50 {
                            cardholderName = String(newValue.prefix(50))
                        }
                    }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(hex: "#F4F4F1"))
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(cardholderNameBorderColor, lineWidth: 1)
            )

            Text("Cardholder Name needs to be the same as Name in KYC. Max 50 characters")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.sand6)

            if let cardholderNameError = cardholderNameError {
                errorRow(message: cardholderNameError)
            }
        }
        .padding(.top, 16)
    }
    
    private var cardNumberField: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Card Number")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.sand6)

                    TextField("XXXX XXXX XXXX XXXX", text: $cardNumber)
                        .font(.system(size: 16, weight: .regular))
                        .foregroundStyle(Color.sand5)
                        .focused($focusedField, equals: .cardNumber)
                        .keyboardType(.numberPad)
                        .onChange(of: cardNumber) { _, newValue in
                            cardNumber = formatCardNumber(newValue)
                        }
                }
                Spacer(minLength: 6)
                cardBrandBadges
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(hex: "#F4F4F1"))
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(cardNumberBorderColor, lineWidth: 1)
            )
            if let cardNumberError = cardNumberError {
                errorRow(message: cardNumberError)
            }
        }
        .padding(.top, 16)
    }
    
    private var countryExpiryAndCvvField: some View {
        VStack(spacing: 0) {
            Button(action: {
                showCountryPicker = true
            }) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Country/ Region")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.sand6)

                    Text(getCountryName())
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(.buttonDarkGray)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)

            Divider()
                .background(countryExpiryAndCvvBorderColor)

            HStack(spacing: 0) {
                expiryDateField

                Divider()
                    .background(countryExpiryAndCvvBorderColor)

                cvvField
            }
            .frame(maxHeight: 60)
        }
        .background(Color(hex: "#F4F4F1"))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(countryExpiryAndCvvBorderColor, lineWidth: 1)
        )
        .padding(.top, 16)
    }
    
    private var expiryDateField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Expiry date")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.sand6)
            
            TextField("MM/YY", text: $expiryDate)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(Color.sand5)
                .focused($focusedField, equals: .expiryDate)
                .keyboardType(.numberPad)
                .onChange(of: expiryDate) { _, newValue in
                    expiryDate = formatExpiryDate(newValue)
                }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var cvvField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("CVV")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.sand6)
            
            TextField("XXX", text: $cvv)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(Color.sand5)
                .focused($focusedField, equals: .cvv)
                .keyboardType(.numberPad)
                .onChange(of: cvv) { _, newValue in
                    if newValue.count > 3 {
                        cvv = String(newValue.prefix(3))
                    }
                }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var cardBrandBadges: some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.white.opacity(0.8))
                .frame(width: 48, height: 36)
                .overlay(
                    ZStack {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 18, height: 18)
                            .offset(x: -6)
                        Circle()
                            .fill(Color.orange)
                            .frame(width: 18, height: 18)
                            .offset(x: 6)
                    }
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color(hex: "#D5D3D0"), lineWidth: 1)
                )

            RoundedRectangle(cornerRadius: 6)
                .fill(Color.white.opacity(0.8))
                .frame(width: 64, height: 36)
                .overlay(
                    Text("VISA")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(Color(hex: "#1A3DAA"))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color(hex: "#D5D3D0"), lineWidth: 1)
                )
        }
    }

    private var cardholderNameBorderColor: Color {
        let isFilled = !cardholderName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return (focusedField == .cardholderName || isFilled) ? .sand6 : Color(hex: "#D5D3D0")
    }

    private var cardNumberBorderColor: Color {
        let isFilled = !cardNumber.filter({ $0.isNumber }).isEmpty
        return (focusedField == .cardNumber || isFilled) ? .sand6 : Color(hex: "#D5D3D0")
    }

    private var countryExpiryAndCvvBorderColor: Color {
        let hasCountry = !selectedCountry.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let hasExpiry = !expiryDate.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let hasCvv = !cvv.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let isFocused = focusedField == .expiryDate || focusedField == .cvv
        return (hasCountry || hasExpiry || hasCvv || isFocused) ? .sand6 : Color(hex: "#D5D3D0")
    }
    
    @ViewBuilder
    private func errorRow(message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.primaryOrange)
            
            Text(message)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.primaryOrange)
            
            Spacer()
        }
    }
    
    // MARK: - Helper Methods
    
    private func getCountryName() -> String {
        if let country = countryService.countries.first(where: { $0.code == selectedCountry }) {
            return country.name
        }
        return "United Arab Emirates"
    }
    
    private func formatCardNumber(_ input: String) -> String {
        let digitsOnly = input.filter { $0.isNumber }
        let limited = String(digitsOnly.prefix(16))
        
        var formatted = ""
        for (index, char) in limited.enumerated() {
            if index > 0 && index % 4 == 0 {
                formatted.append(" ")
            }
            formatted.append(char)
        }
        
        return formatted
    }
    
    private func formatExpiryDate(_ input: String) -> String {
        let digitsOnly = input.filter { $0.isNumber }
        let limited = String(digitsOnly.prefix(4))
        
        if limited.count <= 2 {
            return limited
        } else {
            let month = limited.prefix(2)
            let year = limited.dropFirst(2)
            return "\(month)/\(year)"
        }
    }
    
    private var isFormValid: Bool {
        return !cardholderName.isEmpty &&
               cardNumber.filter { $0.isNumber }.count == 16 &&
               expiryDate.count == 5 &&
               cvv.count == 3
    }
    
    private func handleAddCard() {
        cardholderNameError = nil
        cardNumberError = nil
        expiryDateError = nil
        cvvError = nil
        
        var hasError = false
        
        if cardholderName.isEmpty {
            cardholderNameError = "Cardholder name is required"
            hasError = true
        }
        if cardNumber.filter({ $0.isNumber }).count != 16 {
            cardNumberError = "Please enter a valid card number"
            hasError = true
        }
        if expiryDate.count != 5 {
            expiryDateError = "Please enter a valid expiry date"
            hasError = true
        }
        if cvv.count != 3 {
            cvvError = "Please enter a valid CVV"
            hasError = true
        }
        if !hasError {
            // Extract last 4 digits
            let last4Digits = String(cardNumber.filter { $0.isNumber }.suffix(4))
            
            // Create card object
            let newCard = Card(
                cardholderName: cardholderName,
                cardNumber: last4Digits,
                expiryDate: expiryDate,
                country: selectedCountry,
                fullCardNumber: cardNumber,
                cvv: cvv
            )
            
            // Save to repository
            repository.addCard(newCard)
            
            dismiss()
        }
    }
}

// MARK: - Country Picker Sheet
struct CountryPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedCountry: String
    let countries: [LocalizedCountry]
    @State private var searchText: String = ""
    
    var filteredCountries: [LocalizedCountry] {
        if searchText.isEmpty {
            return countries
        } else {
            return countries.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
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
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        AddCardView()
    }
}

