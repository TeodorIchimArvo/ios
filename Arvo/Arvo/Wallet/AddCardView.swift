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
    
    var body: some View {
        VStack {
            VStack {
                ZStack {
                    ScrollView {
                        VStack(spacing: 0) {
                            formCardSection
                            Spacer(minLength: 150) // Space for buttons and keyboard
                        }
                    }
                    //.background(Color(hex: "#F4F4F1"))
                    
                    bottomButtonsSection
                }
            }
           
            .background(Color.white)
           
            .cornerRadius(20)
            .padding(12)
        }
        .background(Color(hex: "#F4F4F1"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                CircledButton(type: .back) {
                    dismiss()
                }
            }
            ToolbarItem(placement: .principal) {
                Text("Add a Card")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.buttonDarkGray)
            }
        }
        .sheet(isPresented: $showCountryPicker) {
            CountryPickerSheet(selectedCountry: $selectedCountry, countries: countryService.countries)
        }
    }
    
    // MARK: - UI Sections
    
    private var formCardSection: some View {
        VStack(spacing: 16) {
            cardholderNameField
            cardNumberField
            countryRegionField
            expiryAndCvvRow
        }

       // .background(Color(hex: "#F4F4F1"))
        .padding(.horizontal, 12)
        .padding(.top, 24)
    }
    
    private var bottomButtonsSection: some View {
        VStack(spacing: 12) {
            Spacer()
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
            .padding(.bottom, 16)
           // .background(Color(hex: "#F4F4F1"))
        }
    }
    
    // MARK: - Fields
    
    private var cardholderNameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Cardholder Name")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.gray)
            
            TextInput(
                text: $cardholderName,
                placeholder: "",
                validationType: .text,
                errorMessage: cardholderNameError
            )
        }
    }
    
    private var cardNumberField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Card Number")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.gray)
            HStack(spacing: 0) {
                TextField("XXXX XXXX XXXX XXXX", text: $cardNumber)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(.black)
                    .keyboardType(.numberPad)
                    .onChange(of: cardNumber) { _, newValue in
                        cardNumber = formatCardNumber(newValue)
                    }
                
                HStack(spacing: 8) {
                    Image(systemName: "circlebadge.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.orange)
                        .overlay(
                            Image(systemName: "circlebadge.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.red)
                                .offset(x: -8)
                        )
                    
                    Text("VISA")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.blue)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(.blue, lineWidth: 2)
                        )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(hex: "#FBFBF9"))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(cardNumberError != nil ? Color.primaryOrange : Color.filterBorderGray, lineWidth: cardNumberError != nil ? 2 : 1)
            )
            if let cardNumberError = cardNumberError {
                errorRow(message: cardNumberError)
            }
        }
    }
    
    private var countryRegionField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Country/ Region")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.gray)
            
            Button(action: {
                showCountryPicker = true
            }) {
                HStack {
                    Text(getCountryName())
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(.black)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(hex: "#FBFBF9"))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.filterBorderGray, lineWidth: 1)
                )
            }
        }
    }
    
    private var expiryAndCvvRow: some View {
        HStack(spacing: 12) {
            expiryDateField
            cvvField
        }
    }
    
    private var expiryDateField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Expiry date")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.gray)
            
            TextField("MM/YY", text: $expiryDate)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(.black)
                .keyboardType(.numberPad)
                .onChange(of: expiryDate) { _, newValue in
                    expiryDate = formatExpiryDate(newValue)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(hex: "#FBFBF9"))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(expiryDateError != nil ? Color.primaryOrange : Color.filterBorderGray, lineWidth: expiryDateError != nil ? 2 : 1)
                )
            
            if let expiryDateError = expiryDateError {
                errorRow(message: expiryDateError)
            }
        }
    }
    
    private var cvvField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("CVV")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.gray)
            
            TextField("XXX", text: $cvv)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(.black)
                .keyboardType(.numberPad)
                .onChange(of: cvv) { _, newValue in
                    if newValue.count > 3 {
                        cvv = String(newValue.prefix(3))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(hex: "#FBFBF9"))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(cvvError != nil ? Color.primaryOrange : Color.filterBorderGray, lineWidth: cvvError != nil ? 2 : 1)
                )
            
            if let cvvError = cvvError {
                errorRow(message: cvvError)
            }
        }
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

