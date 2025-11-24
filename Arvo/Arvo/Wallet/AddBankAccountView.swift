//
//  AddBankAccountView.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import DesignSystem
import Networking
import SwiftUI

struct AddBankAccountView: View {
    @Environment(\.dismiss) private var dismiss
    
    // Form State
    @State private var accountName: String = ""
    @State private var selectedCountry: String = "AE" // UAE code
    @State private var selectedCurrency: String = "AED"
    @State private var bankName: String = ""
    @State private var branchNumber: String = ""
    @State private var accountNumber: String = ""
    @State private var iban: String = ""
    @State private var swiftCode: String = ""
    @State private var showCountryPicker: Bool = false
    @State private var showCurrencyPicker: Bool = false
    
    // Validation State
    @State private var accountNameError: String? = nil
    @State private var bankNameError: String? = nil
    @State private var branchNumberError: String? = nil
    @State private var accountNumberError: String? = nil
    @State private var ibanError: String? = nil
    @State private var swiftCodeError: String? = nil
    
    @StateObject private var countryService = CountryService.shared
    private let repository = WalletRepository.shared
    
    // Currency options
    private let currencies = ["AED", "USD", "EUR", "GBP", "SAR", "QAR", "OMR", "KWD", "BHD"]
    
    var body: some View {
        VStack {
            VStack {
                ZStack {
                    ScrollView {
                        VStack(spacing: 0) {
                            formCardSection
                            
                            // Terms and Conditions
                            termsAndConditionsSection
                            
                            Spacer(minLength: 150) // Space for buttons and keyboard
                        }
                    }
                    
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
                Text("Add a Bank Account")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.buttonDarkGray)
            }
        }
        .sheet(isPresented: $showCountryPicker) {
            CountryPickerSheet(selectedCountry: $selectedCountry, countries: countryService.countries)
        }
        .sheet(isPresented: $showCurrencyPicker) {
            CurrencyPickerSheet(selectedCurrency: $selectedCurrency, currencies: currencies)
        }
    }
    
    // MARK: - UI Sections
    
    private var formCardSection: some View {
        VStack(spacing: 16) {
            accountNameField
            countryRegionField
            currencyField
            bankNameField
            branchNumberField
            accountNumberField
            ibanAndSwiftRow
        }
        .padding(.horizontal, 12)
        .padding(.top, 24)
    }
    
    private var termsAndConditionsSection: some View {
        HStack(spacing: 4) {
            Text("By adding your bank account you agree with our")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.gray)
            
            Button(action: {
                // Handle terms and conditions tap
            }) {
                Text("Terms and Conditions")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.gray)
                    .underline()
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
    }
    
    private var bottomButtonsSection: some View {
        VStack(spacing: 12) {
            Spacer()
            VStack(spacing: 12) {
                PrimaryButton(
                    title: "Save Bank",
                    style: .primary,
                    state: isFormValid ? .normal : .disabled,
                    widthMode: .fullWidth
                ) {
                    handleSaveBank()
                }
                PrimaryButton(
                    title: "Cancel",
                    style: .secondary,
                    widthMode: .fullWidth
                ) {
                    dismiss()
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
    }
    
    // MARK: - Fields
    
    private var accountNameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Account Name")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.gray)
            
            TextInput(
                text: $accountName,
                placeholder: "",
                validationType: .text,
                errorMessage: accountNameError,
                characterLimit: 50
            )
            
            Text("Should match name on your Arvo Account. Max 50 characters")
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(.gray)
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
                    Image(systemName: "chevron.down")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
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
    
    private var currencyField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Currency of your bank account")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.gray)
            
            Button(action: {
                showCurrencyPicker = true
            }) {
                HStack {
                    Text(selectedCurrency)
                        .font(.system(size: 16, weight: .regular))
                        .foregroundColor(.black)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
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
    
    private var bankNameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Bank Name")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.gray)
            
            TextInput(
                text: $bankName,
                placeholder: "",
                validationType: .text,
                errorMessage: bankNameError
            )
        }
    }
    
    private var branchNumberField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Branch Number")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.gray)
            
            TextInput(
                text: $branchNumber,
                placeholder: "",
                validationType: .text,
                errorMessage: branchNumberError
            )
        }
    }
    
    private var accountNumberField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Account Number")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.gray)
            
            TextField("", text: $accountNumber)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(.black)
                .keyboardType(.numberPad)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(hex: "#FBFBF9"))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(accountNumberError != nil ? Color.primaryOrange : Color.filterBorderGray, lineWidth: accountNumberError != nil ? 2 : 1)
                )
            
            if let accountNumberError = accountNumberError {
                errorRow(message: accountNumberError)
            }
        }
    }
    
    private var ibanAndSwiftRow: some View {
        HStack(spacing: 12) {
            ibanField
            swiftCodeField
        }
    }
    
    private var ibanField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("IBAN")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.gray)
            
            TextField("", text: $iban)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(.black)
                .textInputAutocapitalization(.characters)
                .onChange(of: iban) { _, newValue in
                    iban = newValue.uppercased()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(hex: "#FBFBF9"))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(ibanError != nil ? Color.primaryOrange : Color.filterBorderGray, lineWidth: ibanError != nil ? 2 : 1)
                )
            
            if let ibanError = ibanError {
                errorRow(message: ibanError)
            }
        }
    }
    
    private var swiftCodeField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("SWIFT Code")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.gray)
            
            TextField("", text: $swiftCode)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(.black)
                .textInputAutocapitalization(.characters)
                .onChange(of: swiftCode) { _, newValue in
                    swiftCode = newValue.uppercased()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(hex: "#FBFBF9"))
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(swiftCodeError != nil ? Color.primaryOrange : Color.filterBorderGray, lineWidth: swiftCodeError != nil ? 2 : 1)
                )
            
            if let swiftCodeError = swiftCodeError {
                errorRow(message: swiftCodeError)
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
    
    private var isFormValid: Bool {
        return !accountName.isEmpty &&
               !bankName.isEmpty &&
               !branchNumber.isEmpty &&
               !accountNumber.isEmpty &&
               !iban.isEmpty &&
               !swiftCode.isEmpty
    }
    
    private func handleSaveBank() {
        accountNameError = nil
        bankNameError = nil
        branchNumberError = nil
        accountNumberError = nil
        ibanError = nil
        swiftCodeError = nil
        
        var hasError = false
        
        if accountName.isEmpty {
            accountNameError = "Account name is required"
            hasError = true
        }
        
        if bankName.isEmpty {
            bankNameError = "Bank name is required"
            hasError = true
        }
        
        if branchNumber.isEmpty {
            branchNumberError = "Branch number is required"
            hasError = true
        }
        
        if accountNumber.isEmpty {
            accountNumberError = "Account number is required"
            hasError = true
        }
        
        if iban.isEmpty {
            ibanError = "IBAN is required"
            hasError = true
        }
        
        if swiftCode.isEmpty {
            swiftCodeError = "SWIFT code is required"
            hasError = true
        }
        
        if !hasError {
            // Create bank account object
            let newBankAccount = BankAccount(
                accountName: accountName,
                country: selectedCountry,
                currency: selectedCurrency,
                bankName: bankName,
                branchNumber: branchNumber,
                accountNumber: accountNumber,
                iban: iban,
                swiftCode: swiftCode
            )
            
            // Save to repository
            repository.addBankAccount(newBankAccount)
            
            dismiss()
        }
    }
}

// MARK: - Currency Picker Sheet
struct CurrencyPickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedCurrency: String
    let currencies: [String]
    @State private var searchText: String = ""
    
    var filteredCurrencies: [String] {
        if searchText.isEmpty {
            return currencies
        } else {
            return currencies.filter { $0.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var body: some View {
        NavigationView {
            List {
                ForEach(filteredCurrencies, id: \.self) { currency in
                    Button(action: {
                        selectedCurrency = currency
                        dismiss()
                    }) {
                        HStack {
                            Text(currency)
                                .font(.system(size: 16, weight: .regular))
                                .foregroundColor(.black)
                            
                            Spacer()
                            
                            if currency == selectedCurrency {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.primaryOrange)
                            }
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search currencies")
            .navigationTitle("Currency")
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
        AddBankAccountView()
    }
}


