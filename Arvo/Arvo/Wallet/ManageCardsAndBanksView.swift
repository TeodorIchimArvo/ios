//
//  ManageCardsAndBanksView.swift
//  Arvo
//

import DesignSystem
import SwiftUI

struct ManageCardsAndBanksView<Repository: WalletRepositoryProtocol>: View {
    @ObservedObject private var repository: Repository

    private let onAddCardTapped: (() -> Void)?
    private let onAddBankTapped: (() -> Void)?

    init(
        repository: Repository,
        onAddCardTapped: (() -> Void)? = nil,
        onAddBankTapped: (() -> Void)? = nil
    ) {
        self.repository = repository
        self.onAddCardTapped = onAddCardTapped
        self.onAddBankTapped = onAddBankTapped
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            title
            savedBanksSection
            savedCardsSection
        }
        .padding(.horizontal, 16)
        .padding(.top, 24)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(hex: "#F4F4F1"))
    }

    // MARK: - Title

    private var title: some View {
        Text("Manage Debit Cards & Banks")
            .font(.blinkerSemiBold(size: 24))
            .foregroundColor(.sand2)
    }

    // MARK: - Sections

    private var savedBanksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("SAVED BANKS")
            if repository.bankAccounts.isEmpty {
                emptyStateText(
                    title: "No Bank Accounts Yet.",
                    subtitle: "Add a bank account to withdraw funds from your wallet"
                )
            } else {
                VStack(spacing: 8) {
                    ForEach(repository.bankAccounts) { account in
                        HStack(spacing: 8) {
                            cellContainer {
                                bankAccountRowContent(account: account)
                            }
                            trashCell {
                                repository.removeBankAccount(account)
                            }
                        }
                    }
                }
            }
            addCell(title: "Add A Bank") { onAddBankTapped?() }
        }
    }

    private var savedCardsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("SAVED DEBIT CARDS")
            if repository.cards.isEmpty {
                emptyStateText(
                    title: "No Debit Cards Yet.",
                    subtitle: "Add a debit card to invest or deposit in your Wallet"
                )
            } else {
                VStack(spacing: 8) {
                    ForEach(repository.cards) { card in
                        HStack(spacing: 8) {
                            cellContainer {
                                cardRowContent(card: card)
                            }
                            trashCell {
                                Task { await repository.removeCard(card) }
                            }
                        }
                    }
                }
            }
            addCell(title: "Add A Debit Card") { onAddCardTapped?() }
        }
    }

    // MARK: - Building blocks

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.blinkerSemiBold(size: 14))
            .foregroundColor(Color(hex: "#827B77"))
    }

    private func emptyStateText(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
            Text(subtitle)
        }
        .font(.blinker(size: 12))
        .foregroundColor(Color(hex: "#4C4744"))
    }

    @ViewBuilder
    private func cellContainer<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 44)
            .padding(.horizontal, 12)
            .background(Color.cardFillMedium)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.cardOutline.opacity(0.4), lineWidth: 1)
            )
    }

    private func trashCell(action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: "trash")
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(Color.cardOutline)
                .frame(width: 44, height: 44)
                .background(Color.cardFillMedium)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.cardOutline.opacity(0.4), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    private func addCell(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .semibold))
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundColor(Color(hex: "#131313"))
            .frame(maxWidth: .infinity)
            .frame(height: 36)
            .padding(.horizontal, 16)
            .background(Color.cardFillMedium)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.cardOutlineBright, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Row contents

    private func bankAccountRowContent(account: BankAccount) -> some View {
        HStack(spacing: 12) {
            Image.bankAccount
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.sand2)
            Text(account.bankName.uppercased())
                .font(.blinker(size: 16))
                .foregroundColor(.sand2)
            Spacer()
            Text("Account ending in \(String(account.accountNumber.suffix(2)))")
                .font(.blinker(size: 14))
                .foregroundColor(Color.textDarkBrown)
        }
    }

    private func cardRowContent(card: Card) -> some View {
        HStack(spacing: 12) {
            Image.creditCard
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.sand2)
            Text("\(card.brand ?? "Card") ****\(card.lastFour ?? "")")
                .font(.blinker(size: 16))
                .foregroundColor(Color.textDarkBrown)
            Spacer()
        }
    }
}

// MARK: - Previews

#if DEBUG
private extension BankAccount {
    static let previewEmiratesNBD = BankAccount(
        accountName: "John Doe",
        country: "AE",
        currency: "AED",
        bankName: "Emirates NBD",
        branchNumber: "Emirates Mall, Dubai",
        accountNumber: "1234567890123409",
        iban: "AE33BUKB20201555555555",
        swiftCode: "EBILAEDXXX"
    )

    static let previewHSBC = BankAccount(
        accountName: "John Doe",
        country: "AE",
        currency: "AED",
        bankName: "HSBC UK",
        branchNumber: "Dubai Marina",
        accountNumber: "9876543210000019",
        iban: "AE33HSBC20201888888888",
        swiftCode: "BBMEAEAD"
    )
}

private extension Card {
    static let previewVisa = Card(
        id: UUID(),
        brand: "Visa",
        lastFour: "5933",
        expMonth: 6,
        expYear: 29
    )

    static let previewMastercard = Card(
        id: UUID(),
        brand: "Mastercard",
        lastFour: "0337",
        expMonth: 4,
        expYear: 27
    )
}


#Preview("Empty (no banks, no cards)") {
    ManageCardsAndBanksView(repository: MockWalletRepository())
}

#Preview("Banks only") {
    ManageCardsAndBanksView(
        repository: MockWalletRepository(
            bankAccounts: [.previewEmiratesNBD, .previewHSBC]
        )
    )
}

#Preview("Cards only") {
    ManageCardsAndBanksView(
        repository: MockWalletRepository(
            cards: [.previewVisa]
        )
    )
}

#Preview("Both populated") {
    ManageCardsAndBanksView(
        repository: MockWalletRepository(
            bankAccounts: [.previewEmiratesNBD],
            cards: [.previewVisa, .previewMastercard]
        )
    )
}
#endif
