//
//  DepositFundsView.swift
//  Arvo
//
//  Created by Krzystof Kaczmarek on 03.11.2025.
//

import DesignSystem
import SwiftUI

struct DepositFundsView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var path: [WalletNavigation]
    
    // Form State
    @State private var amount: String = ""
    @State private var selectedCard: Card? = nil
    @State private var selectedBankAccount: BankAccount? = nil
    
    // Validation State
    @State private var amountError: String? = nil
    
    // Sheet State
    @State private var showPaymentMethodPicker: Bool = false
    
    // Success Modal State
    @State private var showSuccessModal: Bool = false
    @State private var depositedAmount: Double = 0
    @State private var newBalance: Double = 0
    
    // Computed property for selected payment method display
    private var selectedPaymentMethodDisplay: String? {
        if let card = selectedCard {
            return "VISA \(card.displayName)"
        } else if let bankAccount = selectedBankAccount {
            return bankAccount.displayName
        }
        return nil
    }
    
    var body: some View {
        VStack(spacing: 0) {
            depositHeader

            ScrollView {
                VStack(spacing: 0) {
                    formCardSection
                    bottomButtonsSection
                }
                .background(Color.white)
                .cornerRadius(20)
                .padding(12)
            }
        }
        .background(Color(hex: "#F4F4F1"))
        .navigationBarHidden(true)
        .resizableSheet(
            isPresented: $showPaymentMethodPicker,
            cornerRadius: 28
        ) {
            PaymentMethodSheet(
                onCardSelected: { card in
                    selectedCard = card
                    selectedBankAccount = nil
                },
                onBankAccountSelected: { bankAccount in
                    selectedBankAccount = bankAccount
                    selectedCard = nil
                },
                onApplePaySelected: {
                    // TODO: route to MakeDepositUseCase with .applePay selection.
                    selectedCard = nil
                    selectedBankAccount = nil
                },
                onWireSelected: {
                    // TODO: route to wire-transfer (WireInstructionsDto) flow.
                    selectedCard = nil
                    selectedBankAccount = nil
                }
            )
        }
        .overlay {
            if showSuccessModal {
                DepositSuccessView(
                    depositedAmount: depositedAmount,
                    newBalance: newBalance,
                    onDismiss: {
                        // Navigate back to wallet root by clearing the path
                        // This will dismiss DepositFundsView and return to WalletView
                        path.removeAll()
                    }
                )
                .transition(.opacity)
                .animation(.easeInOut(duration: 0.3), value: showSuccessModal)
            }
        }
    }
    
    private var depositHeader: some View {
        HStack {
            CircledButton(type: .back) {
                dismiss()
            }
            Spacer()
            Text("Deposit Funds")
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
        VStack(spacing: 24) {
            // Amount Input
            amountInputField
            
            // Payment Method Selection
            paymentMethodField
            
            // Payment Summary
            if selectedPaymentMethodDisplay != nil {
                paymentSummarySection
            }
            
            // Payment Policy Agreement
            paymentPolicyText
        }
        .padding(12)
        .cornerRadius(16)
        .padding(.top, 24)
    }
    
    private var amountInputField: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 0) {
                Text("Enter Deposit Amount")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(Color(hex: "#4C4744"))
                Spacer()
                HStack(spacing: 0) {
                    Text("Balance: ")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(Color(hex: "#4C4744"))
                    CurrencyText.semiBold(value: 0, size: 12)
                }
                
            }

            
            VStack(spacing: 0) {
                // Input field
                HStack(spacing: 8) {
                    // Dirham icon
                    Image.dirhamSign
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 16, height: 16)
                        .foregroundColor(.buttonDarkGray)
                    
                    TextField("0,00", text: $amount)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.black)
                        .keyboardType(.decimalPad)
                        .onChange(of: amount) { _, newValue in
                            amount = formatAmount(newValue)
                        }
                    
                    HStack(spacing: 6) {
                        ForEach(Array([100, 500, 1000, 2000].enumerated()), id: \.offset) { index, value in
                            Button(action: {
                                amount = "\(value)"
                            }) {
                                HStack(spacing: 0) {
                                    Image.dirhamSign
                                        .resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(width: 9, height: 9)
                                        .foregroundColor(.buttonDarkGray)
                                    
                                    Text("\(value)")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(.buttonDarkGray)
                                        .fixedSize(horizontal: true, vertical: false)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(6)
                                .background(Color(hex: "#F4F4F1"))
                                .cornerRadius(4)
                            }
                        }
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 16)
            }
            .background(Color(hex: "#FFFFFF"))
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(amountError != nil ? Color.primaryOrange : Color.filterBorderGray, lineWidth: amountError != nil ? 2 : 1)
            )
            
            if let amountError = amountError {
                errorRow(message: amountError)
            }
        }
    }
    
    private var paymentMethodField: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button(action: {
                showPaymentMethodPicker = true
            }) {
                HStack {
                    if let display = selectedPaymentMethodDisplay {
                        Text(display)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                    } else {
                        Text("Select Payment Method")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.buttonDarkGray)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 16)
                .background(Color.white)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.filterBorderGray, lineWidth: 1)
                )
            }
        }
    }
    
    private var paymentSummarySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Payment Summary")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.buttonDarkGray)
            
            VStack(spacing: 12) {
                // Deposit Amount
                HStack {
                    Text("Deposit Amount")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.gray)
                    Spacer()
                    if let amountValue = Double(amount), amountValue > 0 {
                        HStack(spacing: 4) {
                            Image.dirhamSign
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 12, height: 12)
                                .foregroundColor(.buttonDarkGray)
                            Text(String(format: "%.0f", amountValue))
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.buttonDarkGray)
                        }
                    }
                }
                
                // Payment Method
                HStack {
                    Text("Payment Method")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.gray)
                    Spacer()
                    Text(selectedPaymentMethodDisplay ?? "")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.buttonDarkGray)
                }
                
                // Posting
                HStack {
                    Text("Posting")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.gray)
                    Spacer()
                    Text("Instantly")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.buttonDarkGray)
                }
                
                // Processing Fees
                HStack {
                    Text("Processing Fees")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.gray)
                    Button(action: {
                        // Handle info tap
                    }) {
                        Image(systemName: "info.circle")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                    Spacer()
                    HStack(spacing: 4) {
                        Text("2.5%")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)
                            .strikethrough()
                        Text("Free")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.buttonDarkGray)
                    }
                }
            }
        }
    }
    
    private var paymentPolicyText: some View {
        HStack(alignment: .top, spacing: 0) {
            Text("By confirming, you agree with our ")
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(Color(hex: "#4C4744"))
            
            Button(action: {
                // Handle payment policy tap
            }) {
                Text("Payment Policy")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(Color(hex: "#4C4744"))
                    .underline()
            }
            Spacer()
        }
    }
    
    private var bottomButtonsSection: some View {
        VStack(spacing: 12) {
            VStack(spacing: 12) {
                PrimaryButton(
                    title: "Confirm and Deposit",
                    style: .primary,
                    state: isFormValid ? .normal : .disabled,
                    widthMode: .fullWidth,
                    action: {
                    handleDeposit()
                })
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 16)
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
    
    private func formatAmount(_ input: String) -> String {
        // Allow only numbers and one decimal point
        let filtered = input.filter { "0123456789.".contains($0) }
        
        // Ensure only one decimal point
        let components = filtered.components(separatedBy: ".")
        if components.count > 2 {
            return components[0] + "." + components[1]
        }
        
        // Limit to 2 decimal places
        if let decimalIndex = filtered.firstIndex(of: ".") {
            let decimalPart = filtered[filtered.index(after: decimalIndex)...]
            if decimalPart.count > 2 {
                let wholePart = filtered[..<filtered.index(after: decimalIndex)]
                let limitedDecimal = decimalPart.prefix(2)
                return String(wholePart) + String(limitedDecimal)
            }
        }
        
        return filtered
    }
    
    private var isFormValid: Bool {
        guard let amountValue = Double(amount), amountValue > 0 else {
            return false
        }
        return selectedCard != nil || selectedBankAccount != nil
    }
    
    private func handleDeposit() {
        amountError = nil
        
        guard let amountValue = Double(amount), amountValue > 0 else {
            amountError = "Please enter a valid amount"
            return
        }
        
        guard selectedCard != nil || selectedBankAccount != nil else {
            amountError = "Please select a payment method"
            return
        }
        
        // TODO: Handle deposit (call backend API, etc.)
        if let card = selectedCard {
            print("Depositing \(amountValue) from card: \(card.displayName)")
        } else if let bankAccount = selectedBankAccount {
            print("Depositing \(amountValue) from bank account: \(bankAccount.displayName)")
        }
        
        // Mock: Calculate new balance (current balance + deposited amount)
        // In a real app, this would come from the backend after successful deposit
        let currentBalance: Double = 0 // Mock current balance
        
        // Store values for the success modal
        depositedAmount = amountValue
        newBalance = currentBalance + amountValue
        
        // Show success modal
        withAnimation {
            showSuccessModal = true
        }
    }
}

#Preview {
    NavigationStack {
        DepositFundsView(path: .constant([]))
    }
}

