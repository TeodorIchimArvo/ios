//
//  ChoosePaymentView.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import DesignSystem
import SwiftUI

struct ChoosePaymentView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPaymentCategory: PaymentMethodCategory? = nil
    @State private var navigationPath = NavigationPath()
    @ObservedObject private var repository = WalletRepository.shared
    
    // Optional selection actions - when provided, they override default selection behavior
    var onCardSelected: ((Card) -> Void)?
    var onBankAccountSelected: ((BankAccount) -> Void)?
    
    var body: some View {
        VStack(spacing: 0) {
            customHeader(title: "Choose Payment Method")

            ScrollView {
                VStack(spacing: 32) {
                    paymentSection(
                        title: "Apple Pay",
                        iconImage: nil,
                        feeText: "Fee: 2,5% Free",
                        isStrikethrough: true,
                        paymentMethod: .applePay
                    ) {
                        applePayOption
                    }

                    paymentSection(
                        title: "Saved Cards",
                        iconImage: Image.creditCard,
                        feeText: "Fee: 2,5% Free",
                        isStrikethrough: true,
                        paymentMethod: .savedCards
                    ) {
                        savedCardsSection
                    }

                    paymentSection(
                        title: "Saved Banks",
                        iconImage: Image.bankAccount,
                        feeText: "Fee: Free",
                        isStrikethrough: false,
                        paymentMethod: .savedBanks
                    ) {
                        savedBanksSection
                    }

                    Spacer(minLength: 100)
                }
                .padding(.horizontal, 16)
                .padding(.top, 24)
            }
        }
        .background(Color(hex: "#F4F4F1"))
        .navigationBarHidden(true)
    }

    private func customHeader(title: String) -> some View {
        HStack {
            CircledButton(type: .back) {
                dismiss()
            }
            Spacer()
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.buttonDarkGray)
            Spacer()
            Color.clear.frame(width: 40, height: 40)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 8)
    }
    
    // MARK: - Payment Section
    private func paymentSection<Content: View>(
        title: String,
        iconImage: Image?,
        feeText: String,
        isStrikethrough: Bool,
        paymentMethod: PaymentMethodCategory,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                HStack(spacing: 8) {
                    if let iconImage {
                        iconImage
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(Color(hex: "#87A533"))
                        
                    }
                    Text(title)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.sand2)
                }
                
                Spacer()
                
                // Fee Information
                HStack(spacing: 4) {
                    if isStrikethrough {
                        Text("Fee: ")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(Color(hex: "#827B77"))
                        
                        Text("2,5%")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.sand2)
                            .strikethrough()
                        
                        Text(" Free")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.sand2)
                    } else {
                        Text(feeText)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.sand2)
                    }
                    
                    Button(action: {
                        // Handle info tap
                    }) {
                        Image(systemName: "info.circle")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.sand2)
                    }
                }
            }
            
            // Content
            content()
        }
    }
    
    // MARK: - Apple Pay Option
    private var applePayOption: some View {
        Button(action: {
            selectedPaymentCategory = .applePay
        }) {
            HStack(spacing: 16) {
                // Apple Pay Content
                HStack(spacing: 8) {
                    Image.applePay
                }
                
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.mortar3, lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Add Card Button
    private var addCardButton: some View {
        NavigationLink(value: WalletNavigation.addCard) {
            HStack(spacing: 8) {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(hex: "#131313"))
                
                Text("Add a Card")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "#131313"))
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.clear)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.mortar3, lineWidth: 1)
            )
        }
    }
    
    // MARK: - Add Bank Button
    private var addBankButton: some View {
        NavigationLink(value: WalletNavigation.addBank) {
            HStack(spacing: 8) {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color(hex: "#131313"))
                
                Text("Add a Bank")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "#131313"))
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.clear)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.mortar3, lineWidth: 1)
            )
        }
    }
    
    // MARK: - Saved Cards Section
    private var savedCardsSection: some View {
        VStack(spacing: 12) {
            // Display saved cards
            ForEach(repository.cards) { card in
                cardRow(card: card)
            }
            
            // Add Card Button
            addCardButton
        }
    }
    
    // MARK: - Saved Banks Section
    private var savedBanksSection: some View {
        VStack(spacing: 12) {
            // Display saved bank accounts
            ForEach(repository.bankAccounts) { bankAccount in
                bankAccountRow(bankAccount: bankAccount)
            }
            
            // Add Bank Button
            addBankButton
        }
    }
    
    // MARK: - Card Row
    private func cardRow(card: Card) -> some View {
        Button(action: {
            if let onCardSelected = onCardSelected {
                // Use external selection handler
                onCardSelected(card)
                dismiss()
            } else {
                // Use internal selection
                selectedPaymentCategory = .savedCards
            }
        }) {
            HStack {
                Text("VISA ****\(card.cardNumber)")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.sand2)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.mortar3, lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Bank Account Row
    private func bankAccountRow(bankAccount: BankAccount) -> some View {
        Button(action: {
            if let onBankAccountSelected = onBankAccountSelected {
                // Use external selection handler
                onBankAccountSelected(bankAccount)
                dismiss()
            } else {
                // Use internal selection
                selectedPaymentCategory = .savedBanks
            }
        }) {
            HStack {
                Text(bankAccount.bankName.uppercased())
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.sand2)

                Spacer()

                Text("Account ending in \(String(bankAccount.accountNumber.suffix(2)))")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(Color(hex: "#353231"))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .background(Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.mortar3, lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview("Default") {
    ChoosePaymentView()
}

#Preview("With Selection Actions") {
    ChoosePaymentView(
        onCardSelected: { card in
            print("Selected card: \(card.displayName)")
        },
        onBankAccountSelected: { bankAccount in
            print("Selected bank account: \(bankAccount.displayName)")
        }
    )
}
