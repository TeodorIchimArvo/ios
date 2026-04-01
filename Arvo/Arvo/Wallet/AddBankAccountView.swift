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
    @FocusState private var focusedField: Field?
    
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

    private enum Field: Hashable {
        case accountName
        case bankName
        case branchNumber
        case accountNumber
        case iban
        case swiftCode
    }
    
    var body: some View {
        VStack(spacing: 0) {
            addBankHeader

            ScrollView {
                VStack(spacing: 0) {
                    formCardSection
                    termsAndConditionsSection
                    Spacer()
                    bottomButtonsSection
                }
                .background(Color.white)
                .cornerRadius(20)
                .padding(12)
            }
        }
        .background(Color(hex: "#F4F4F1"))
        .navigationBarHidden(true)
        .sheet(isPresented: $showCountryPicker) {
            CountryPickerSheet(selectedCountry: $selectedCountry, countries: countryService.countries)
        }
        .sheet(isPresented: $showCurrencyPicker) {
            CurrencyPickerSheet(selectedCurrency: $selectedCurrency, currencies: currencies)
        }
    }
    
    private var addBankHeader: some View {
        HStack {
            CircledButton(type: .back) {
                dismiss()
            }
            Spacer()
            Text("Add a Bank Account")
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
            accountNameField
            countryRegionField
            currencyField
            bankNameField
            branchNumberField
            accountAndBankCodesGroup
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
    }
    
    private var termsAndConditionsSection: some View {
        (
            Text("By adding your bank account you agree with our ")
                .underline(false)
            +
            Text("Terms and Conditions")
                .underline()
                .font(.system(size: 12, weight: .semibold))
        )
        .font(.system(size: 12, weight: .regular))
        .foregroundColor(.sand6)
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .onTapGesture {
            // Handle terms and conditions tap
        }
    }
    
    private var bottomButtonsSection: some View {
        VStack(spacing: 12) {
            PrimaryButton(
                title: "Save Bank",
                style: .primary,
                state: isFormValid ? .normal : .disabled,
                widthMode: .fullWidth,
                action: {
                    handleSaveBank()
                }
            )
            PrimaryButton(
                title: "Cancel",
                style: .secondary,
                widthMode: .fullWidth,
                action: { dismiss() }
            )
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 16)
    }
    
    // MARK: - Fields
    
    private var accountNameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Account Name")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.sand6)
                
                TextField("", text: $accountName)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(Color.sand2)
                    .focused($focusedField, equals: .accountName)
                    .onChange(of: accountName) { _, newValue in
                        if newValue.count > 50 {
                            accountName = String(newValue.prefix(50))
                        }
                    }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(hex: "#FBFBF9"))
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(accountNameBorderColor, lineWidth: 1)
            )
            
            Text("Account Name needs to be the same as Name in KYC. Max 50 characters")
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(.sand6)

            if let accountNameError = accountNameError {
                errorRow(message: accountNameError)
            }
        }
        .padding(.top, 16)
    }
    
    private var countryRegionField: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: {
                showCountryPicker = true
            }) {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Country/ Region")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(.sand6)
                        
                        Text(getCountryName())
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(.buttonDarkGray)
                    }
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.sand5)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(hex: "#FBFBF9"))
                .cornerRadius(14)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(countryBorderColor, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 16)
    }
    
    private var currencyField: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: {
                showCurrencyPicker = true
            }) {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Currency of your bank account")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundColor(.sand6)
                        
                        Text(selectedCurrency)
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(.buttonDarkGray)
                    }
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.sand5)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(hex: "#FBFBF9"))
                .cornerRadius(14)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(currencyBorderColor, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
        }
        .padding(.top, 16)
    }
    
    private var bankNameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Bank Name")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.sand6)
                
                TextField("", text: $bankName)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(Color.sand2)
                    .focused($focusedField, equals: .bankName)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(hex: "#FBFBF9"))
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(bankNameBorderColor, lineWidth: 1)
            )
            
            if let bankNameError = bankNameError {
                errorRow(message: bankNameError)
            }
        }
        .padding(.top, 16)
    }
    
    private var branchNumberField: some View {
        VStack(alignment: .leading, spacing: 8) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Branch Number")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.sand6)
                
                TextField("", text: $branchNumber)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(Color.sand2)
                    .focused($focusedField, equals: .branchNumber)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(hex: "#FBFBF9"))
            .cornerRadius(14)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(branchNumberBorderColor, lineWidth: 1)
            )
            
            if let branchNumberError = branchNumberError {
                errorRow(message: branchNumberError)
            }
        }
        .padding(.top, 16)
    }
    
    
    @ViewBuilder
    private var accountAndBankCodesGroup: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Account Number")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.sand6)
                
                TextField("", text: $accountNumber)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(Color.sand2)
                    .keyboardType(.numberPad)
                    .focused($focusedField, equals: .accountNumber)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Divider()
                .background(accountAndCodesBorderColor)
            
            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("IBAN")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.sand6)
                    
                    TextField("", text: $iban)
                        .font(.system(size: 16, weight: .regular))
                        .foregroundStyle(Color.sand2)
                        .textInputAutocapitalization(.characters)
                        .focused($focusedField, equals: .iban)
                        .onChange(of: iban) { _, newValue in
                            iban = newValue.uppercased()
                        }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                
                Divider()
                    .background(accountAndCodesBorderColor)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("SWIFT Code")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.sand6)
                    
                    TextField("", text: $swiftCode)
                        .font(.system(size: 16, weight: .regular))
                        .foregroundStyle(Color.sand2)
                        .textInputAutocapitalization(.characters)
                        .focused($focusedField, equals: .swiftCode)
                        .onChange(of: swiftCode) { _, newValue in
                            swiftCode = newValue.uppercased()
                        }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .background(Color(hex: "#FBFBF9"))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(accountAndCodesBorderColor, lineWidth: 1)
        )
        .padding(.top, 16)
        
        if let accountNumberError = accountNumberError {
            errorRow(message: accountNumberError)
        } else if let ibanError = ibanError {
            errorRow(message: ibanError)
        } else if let swiftCodeError = swiftCodeError {
            errorRow(message: swiftCodeError)
        }
    }

    private var accountNameBorderColor: Color {
        let filled = !accountName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return (focusedField == .accountName || filled) ? .sand6 : Color(hex: "#D5D3D0")
    }
    
    private var countryBorderColor: Color {
        let filled = !selectedCountry.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return filled ? .sand6 : Color(hex: "#D5D3D0")
    }
    
    private var currencyBorderColor: Color {
        let filled = !selectedCurrency.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return filled ? .sand6 : Color(hex: "#D5D3D0")
    }
    
    private var bankNameBorderColor: Color {
        let filled = !bankName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return (focusedField == .bankName || filled) ? .sand6 : Color(hex: "#D5D3D0")
    }
    
    private var branchNumberBorderColor: Color {
        let filled = !branchNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return (focusedField == .branchNumber || filled) ? .sand6 : Color(hex: "#D5D3D0")
    }
    
    private var accountAndCodesBorderColor: Color {
        let hasAccount = !accountNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let hasIban = !iban.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let hasSwift = !swiftCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let isFocused = focusedField == .accountNumber || focusedField == .iban || focusedField == .swiftCode
        return (hasAccount || hasIban || hasSwift || isFocused) ? .sand6 : Color(hex: "#D5D3D0")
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


