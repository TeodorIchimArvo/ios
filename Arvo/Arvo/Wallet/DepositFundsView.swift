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
    @State private var selectedPaymentMethod: PaymentMethod? = nil
    
    // Validation State
    @State private var amountError: String? = nil
    
    var body: some View {
        VStack {
            VStack {
                ZStack {
                    ScrollView {
                        VStack(spacing: 0) {
                            formCardSection
                            bottomButtonsSection
                        }
                        .background(Color.white)
                        .cornerRadius(20)
                    }
                }
            }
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
                Text("Deposit Funds")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.buttonDarkGray)
            }
        }
    }
    
    // MARK: - UI Sections
    
    private var formCardSection: some View {
        VStack(spacing: 24) {
            // Amount Input
            amountInputField
            
            // Payment Method Selection
            paymentMethodField
            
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
            Text("Deposit From")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.gray)
            
            Button(action: {
                path.append(.choosePaymentMethod)
            }) {
                HStack {
                    if let selectedPaymentMethod = selectedPaymentMethod {
                        Image(systemName: selectedPaymentMethod.icon)
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.buttonDarkGray)
                        
                        Text(selectedPaymentMethod.displayName)
                            .font(.system(size: 16, weight: .regular))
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
                    widthMode: .fullWidth
                ) {
                    handleDeposit()
                }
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
        return selectedPaymentMethod != nil
    }
    
    private func handleDeposit() {
        amountError = nil
        
        guard let amountValue = Double(amount), amountValue > 0 else {
            amountError = "Please enter a valid amount"
            return
        }
        
        guard selectedPaymentMethod != nil else {
            amountError = "Please select a payment method"
            return
        }
        
        // TODO: Handle deposit (call backend API, etc.)
        print("Depositing \(amountValue) from \(selectedPaymentMethod?.displayName ?? "")")
        dismiss()
    }
}

#Preview {
    NavigationStack {
        DepositFundsView(path: .constant([]))
    }
}

