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

    /// Optional back-action override. When supplied, the back button calls
    /// this closure instead of dismissing the surrounding sheet — used by
    /// the in-sheet swap router so "back" returns to ChoosePaymentView.
    var onBack: (() -> Void)?

    /// Optional save-action override. When supplied, after a successful save
    /// the form calls this closure (with the bank name) instead of dismissing
    /// — lets the surrounding sheet swap back to manage and the wallet show a
    /// success toast.
    var onBankSaved: ((String) -> Void)?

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

    // KYC name expected from the user's Profile — populated on .task.
    @State private var expectedKycName: String = ""

    // Validation State
    @State private var accountNameError: String? = nil
    @State private var bankNameError: String? = nil
    @State private var branchNumberError: String? = nil
    @State private var accountNumberError: String? = nil
    @State private var ibanError: String? = nil
    @State private var swiftCodeError: String? = nil

    private let kycNameProvider: KycNameProvider = .makeDefault()
    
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
                    saveButton
                }
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(Color(hex: "#F4F4F1"))
        .navigationBarHidden(true)
        .task {
            expectedKycName = await kycNameProvider.currentName()
            validateKycName()
        }
        .sheet(isPresented: $showCountryPicker) {
            CountryPickerSheet(selectedCountry: $selectedCountry, countries: countryService.countries)
        }
        .sheet(isPresented: $showCurrencyPicker) {
            CurrencyPickerSheet(selectedCurrency: $selectedCurrency, currencies: currencies)
        }
    }
    
    private func handleBack() {
        if let onBack {
            onBack()
        } else {
            dismiss()
        }
    }

    private var addBankHeader: some View {
        HStack(spacing: 12) {
            CircledButton(type: .back) {
                handleBack()
            }
            Text("Add a Bank Account")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.buttonDarkGray)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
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
    
    private var saveButton: some View {
        PrimaryButton(
            title: "Save Bank",
            style: .primary,
            state: isFormValid ? .normal : .disabled,
            widthMode: .fullWidth,
            action: {
                handleSaveBank()
            }
        )
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 16)
    }
    
    // MARK: - Fields
    
    private var accountNameField: some View {
        VStack(alignment: .leading, spacing: 0) {
            fieldShell(borderColor: accountNameBorderColor) {
                fieldLabel("Account Name")
                TextField("e.g. John Doe", text: $accountName)
                    .font(.blinker(size: 16))
                    .foregroundStyle(Color.textVeryDarkGray)
                    .focused($focusedField, equals: .accountName)
                    .onChange(of: accountName) { _, newValue in
                        if newValue.count > 50 {
                            accountName = String(newValue.prefix(50))
                        }
                        validateKycName()
                    }
            }

            if let accountNameError {
                errorRow(message: accountNameError)
            } else {
                Text("Account Name needs to be the same as Name in KYC. Max 50 characters")
                    .font(.blinker(size: 12))
                    .foregroundColor(Color.cardOutline)
            }
        }
        .padding(.top, 16)
    }

    private func validateKycName() {
        let normalized = KycNameProvider.normalizeWhitespace(accountName)
        guard !normalized.isEmpty, !expectedKycName.isEmpty else {
            accountNameError = nil
            return
        }
        if normalized.caseInsensitiveCompare(expectedKycName) == .orderedSame {
            accountNameError = nil
        } else {
            accountNameError = "Account Name needs to be the same as Name in KYC."
        }
    }
    
    private var countryRegionField: some View {
        Button(action: { showCountryPicker = true }) {
            pickerShell(label: "Country/ Region", value: getCountryName(), borderColor: countryBorderColor)
        }
        .buttonStyle(.plain)
        .padding(.top, 16)
    }

    private var currencyField: some View {
        Button(action: { showCurrencyPicker = true }) {
            pickerShell(label: "Currency of your bank account", value: selectedCurrency, borderColor: currencyBorderColor)
        }
        .buttonStyle(.plain)
        .padding(.top, 16)
    }
    
    private var bankNameField: some View {
        VStack(alignment: .leading, spacing: 8) {
            fieldShell(borderColor: bankNameBorderColor) {
                fieldLabel("Bank Name")
                TextField("e.g. Emirates NBD", text: $bankName)
                    .font(.blinker(size: 16))
                    .foregroundStyle(Color.textVeryDarkGray)
                    .focused($focusedField, equals: .bankName)
            }
            if let bankNameError {
                errorRow(message: bankNameError)
            }
        }
        .padding(.top, 16)
    }

    private var branchNumberField: some View {
        VStack(alignment: .leading, spacing: 8) {
            fieldShell(borderColor: branchNumberBorderColor) {
                fieldLabel("Branch Number")
                TextField("e.g. Emirates Mall, Dubai", text: $branchNumber)
                    .font(.blinker(size: 16))
                    .foregroundStyle(Color.textVeryDarkGray)
                    .focused($focusedField, equals: .branchNumber)
            }
            if let branchNumberError {
                errorRow(message: branchNumberError)
            }
        }
        .padding(.top, 16)
    }
    
    
    @ViewBuilder
    private var accountAndBankCodesGroup: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                fieldLabel("Account Number")
                TextField("e.g. 1234567890123456", text: $accountNumber)
                    .font(.blinker(size: 16))
                    .foregroundStyle(Color.textVeryDarkGray)
                    .keyboardType(.numberPad)
                    .focused($focusedField, equals: .accountNumber)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)

            Divider().background(accountAndCodesBorderColor)

            HStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 8) {
                    fieldLabel("IBAN")
                    TextField("e.g. AE33BUKB20201555555555", text: $iban)
                        .font(.blinker(size: 16))
                        .foregroundStyle(Color.textVeryDarkGray)
                        .textInputAutocapitalization(.characters)
                        .focused($focusedField, equals: .iban)
                        .onChange(of: iban) { _, newValue in iban = newValue.uppercased() }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)

                Divider().background(accountAndCodesBorderColor)

                VStack(alignment: .leading, spacing: 8) {
                    fieldLabel("SWIFT Code")
                    TextField("e.g. EBILAEDXXX", text: $swiftCode)
                        .font(.blinker(size: 16))
                        .foregroundStyle(Color.textVeryDarkGray)
                        .textInputAutocapitalization(.characters)
                        .focused($focusedField, equals: .swiftCode)
                        .onChange(of: swiftCode) { _, newValue in swiftCode = newValue.uppercased() }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .background(Color.cardFillMedium)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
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
        if accountNameError != nil { return .primaryOrange }
        return Self.fieldBorderColor
    }

    private var countryBorderColor: Color { Self.fieldBorderColor }
    private var currencyBorderColor: Color { Self.fieldBorderColor }
    private var bankNameBorderColor: Color { Self.fieldBorderColor }
    private var branchNumberBorderColor: Color { Self.fieldBorderColor }
    private var accountAndCodesBorderColor: Color { Self.fieldBorderColor }

    private static let fieldBorderColor = Color.cardOutline.opacity(0.6)

    // MARK: - Shared field shells

    @ViewBuilder
    private func fieldShell<Content: View>(
        borderColor: Color,
        @ViewBuilder _ content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.cardFillMedium)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(borderColor, lineWidth: 1)
        )
    }

    private func pickerShell(label: String, value: String, borderColor: Color) -> some View {
        fieldShell(borderColor: borderColor) {
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    fieldLabel(label)
                    Text(value)
                        .font(.blinker(size: 16))
                        .foregroundColor(Color.textVeryDarkGray)
                }
                Spacer()
                Image(systemName: "chevron.down")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Color.cardOutline)
            }
        }
    }

    private func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(.blinker(size: 12))
            .foregroundColor(Color.cardOutline)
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
        return accountNameError == nil &&
               !accountName.isEmpty &&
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

            if let onBankSaved {
                onBankSaved(bankName)
            } else {
                dismiss()
            }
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


