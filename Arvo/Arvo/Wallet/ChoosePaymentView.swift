//
//  ChoosePaymentView.swift
//  Arvo
//

import DesignSystem
import SwiftUI

struct ChoosePaymentView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var repository = WalletRepository.shared

    var onCardSelected: ((Card) -> Void)?
    var onBankAccountSelected: ((BankAccount) -> Void)?
    var onApplePaySelected: (() -> Void)?
    var onWireSelected: (() -> Void)?
    var onAddCardTapped: (() -> Void)?
    var onAddBankTapped: (() -> Void)?

    private var isApplePayAvailable: Bool {
        PaymentsComposition.shared.isApplePayAvailable
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            VStack(spacing: 24) {
                recommendedSection
                alternativeSection
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 24)
        }
        .background(Color(hex: "#F4F4F1"))
        .navigationBarHidden(true)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            CircledButton(type: .back) {
                dismiss()
            }
            Spacer()
            Text("Choose Payment Method")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.buttonDarkGray)
            Spacer()
            Color.clear.frame(width: 40, height: 40)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    // MARK: - Sections

    private var recommendedSection: some View {
        groupedSection(
            title: "RECOMMENDED PAYMENT METHODS",
            subtitle: "No convenience fee"
        ) {
            wireTransferRow
            ForEach(repository.bankAccounts) { account in
                Divider().padding(.leading, 16)
                bankAccountRow(account: account)
            }
            Divider().padding(.leading, 16)
            addBankRow
        }
    }

    private var alternativeSection: some View {
        groupedSection(
            title: "ALTERNATIVE PAYMENT METHODS",
            subtitle: "A convenience fee may apply when using alternative payment methods"
        ) {
            if isApplePayAvailable {
                applePayRow
                if !repository.cards.isEmpty || true {
                    Divider().padding(.leading, 16)
                }
            }
            ForEach(Array(repository.cards.enumerated()), id: \.element.id) { index, card in
                if index > 0 || isApplePayAvailable {
                    Divider().padding(.leading, 16)
                }
                cardRow(card: card)
            }
            if !repository.cards.isEmpty || isApplePayAvailable {
                Divider().padding(.leading, 16)
            }
            addCardRow
        }
    }

    // MARK: - Generic grouped section

    @ViewBuilder
    private func groupedSection<Content: View>(
        title: String,
        subtitle: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .tracking(0.6)
                .foregroundColor(Color(hex: "#827B77"))

            Text(subtitle)
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(Color(hex: "#827B77"))

            VStack(spacing: 0) {
                content()
            }
            .background(Color.white)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.mortar3, lineWidth: 1)
            )
            .padding(.top, 4)
        }
    }

    // MARK: - Rows

    private var wireTransferRow: some View {
        Button {
            if let onWireSelected {
                onWireSelected()
                dismiss()
            } else {
                dismiss()
            }
        } label: {
            HStack(spacing: 12) {
                Image.bankAccount
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.sand2)
                Text("Wire Transfer")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.sand2)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func bankAccountRow(account: BankAccount) -> some View {
        Button {
            if let onBankAccountSelected {
                onBankAccountSelected(account)
                dismiss()
            } else {
                dismiss()
            }
        } label: {
            HStack(spacing: 12) {
                Image.bankAccount
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.sand2)
                Text(account.bankName.uppercased())
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.sand2)
                Spacer()
                Text("Account ending in \(String(account.accountNumber.suffix(2)))")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(Color(hex: "#353231"))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var addBankRow: some View {
        Button {
            onAddBankTapped?()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(hex: "#131313"))
                Text("Add A Bank")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "#131313"))
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var applePayRow: some View {
        Button {
            if let onApplePaySelected {
                onApplePaySelected()
                dismiss()
            } else {
                dismiss()
            }
        } label: {
            HStack(spacing: 12) {
                Image.applePay
                    .resizable()
                    .scaledToFit()
                    .frame(height: 20)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func cardRow(card: Card) -> some View {
        Button {
            if let onCardSelected {
                onCardSelected(card)
                dismiss()
            } else {
                dismiss()
            }
        } label: {
            HStack(spacing: 12) {
                Image.creditCard
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.sand2)
                Text("\(card.brand ?? "Card") ****\(card.lastFour ?? "")")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.sand2)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var addCardRow: some View {
        Button {
            onAddCardTapped?()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Color(hex: "#131313"))
                Text("Add A Debit Card")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color(hex: "#131313"))
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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
