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
        ScrollView {
            VStack(spacing: 32) {
                // Apple Pay Section
                paymentSection(
                    title: "Apple Pay",
                    iconImage: nil,
                    feeText: "Fee: 2,5% Free",
                    isStrikethrough: true,
                    paymentMethod: .applePay
                ) {
                    applePayOption
                }
                
                // Saved Cards Section
                paymentSection(
                    title: "Saved Cards",
                    iconImage: Image.creditCard,
                    feeText: "Fee: 2,5% Free",
                    isStrikethrough: true,
                    paymentMethod: .savedCards
                ) {
                    savedCardsSection
                }
                
                // Saved Banks Section
                paymentSection(
                    title: "Saved Banks",
                    iconImage: Image.bankAccount,
                    feeText: "Fee: Free",
                    isStrikethrough: false,
                    paymentMethod: .savedBanks
                ) {
                    savedBanksSection
                }
                
                Spacer(minLength: 100) // Space for tab bar
            }
            .padding(.horizontal, 16)
            .padding(.top, 24)
        }
        .background(Color(hex: "#F4F4F1")) // Light beige background
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                CircledButton(type: .back) {
                    dismiss()
                }
            }
            
            ToolbarItem(placement: .principal) {
                Text("Choose Payment Method")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.buttonDarkGray)
            }
        }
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
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.buttonDarkGray)
                }
                
                Spacer()
                
                // Fee Information
                HStack(spacing: 4) {
                    if isStrikethrough {
                        Text("Fee: ")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.buttonDarkGray)
                        
                        Text("2,5%")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.buttonDarkGray)
                            .strikethrough()
                        
                        Text(" Free")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.buttonDarkGray)
                    } else {
                        Text(feeText)
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.buttonDarkGray)
                    }
                    
                    Button(action: {
                        // Handle info tap
                    }) {
                        Image(systemName: "info.circle")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(.buttonDarkGray)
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
            .padding(.vertical, 16)
            .background(Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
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
                    .foregroundColor(.buttonDarkGray)
                
                Text("Add a Card")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.buttonDarkGray)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
            )
        }
    }
    
    // MARK: - Add Bank Button
    private var addBankButton: some View {
        NavigationLink(value: WalletNavigation.addBank) {
            HStack(spacing: 8) {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.buttonDarkGray)
                
                Text("Add a Bank")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.buttonDarkGray)
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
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
            HStack(spacing: 16) {
                // Card Icon
//                Image(systemName: "creditcard.fill")
//                    .font(.system(size: 20, weight: .medium))
//                    .foregroundColor(Color(hex: "#87A533"))
//                
                VStack(alignment: .leading, spacing: 4) {
//                    Text(card.cardholderName)
//                        .font(.system(size: 16, weight: .bold))
//                        .foregroundColor(.buttonDarkGray)
                    
                    Text(card.displayName)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
//                // Delete Button
//                Button(action: {
//                    repository.removeCard(card)
//                }) {
//                    Image(systemName: "trash")
//                        .font(.system(size: 16, weight: .medium))
//                        .foregroundColor(.red)
//                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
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
            HStack(spacing: 16) {
                // Bank Icon
                Image(systemName: "building.columns.fill")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(Color(hex: "#87A533"))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(bankAccount.accountName)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.buttonDarkGray)
                    
                    Text(bankAccount.displayName)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                // Delete Button
                Button(action: {
                    repository.removeBankAccount(bankAccount)
                }) {
                    Image(systemName: "trash")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.red)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.2), lineWidth: 1)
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
