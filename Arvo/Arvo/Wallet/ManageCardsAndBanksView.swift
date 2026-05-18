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
        VStack(alignment: .leading, spacing: 12) {
            title
            savedBanksSection
            savedCardsSection
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(hex: "#F4F4F1"))
    }

    // MARK: - Title

    private var title: some View {
        Text("Manage Debit Cards & Banks")
            .font(.blinkerSemiBold(size: 24))
            .foregroundColor(.sand2)
            .padding(.bottom, 24)
    }

    // MARK: - Sections

    private var savedBanksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            WalletSectionHeader("Saved Banks")
            if repository.bankAccounts.isEmpty {
                emptyStateText(
                    title: "No Bank Accounts Yet.",
                    subtitle: "Add a bank account to withdraw funds from your wallet"
                )
            } else {
                VStack(spacing: 8) {
                    ForEach(repository.bankAccounts) { account in
                        HStack(spacing: 8) {
                            WalletCellContainer {
                                WalletPaymentRowContent(
                                    icon: Image.bankAccount.renderingMode(.template),
                                    title: account.bankName.uppercased(),
                                    trailing: "Account ending in \(String(account.accountNumber.suffix(2)))"
                                )
                            }
                            WalletTrashCell {
                                repository.removeBankAccount(account)
                            }
                        }
                    }
                }
            }
            WalletAddCell(title: "Add A Bank") { onAddBankTapped?() }
        }
    }

    private var savedCardsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            WalletSectionHeader("Saved Debit Cards")
            if repository.cards.isEmpty {
                emptyStateText(
                    title: "No Debit Cards Yet.",
                    subtitle: "Add a debit card to invest or deposit in your Wallet"
                )
            } else {
                VStack(spacing: 8) {
                    ForEach(repository.cards) { card in
                        HStack(spacing: 8) {
                            WalletCellContainer {
                                WalletBrandedRowContent(
                                    badge: .cardBrand(for: card.brand),
                                    title: "\(card.brand ?? "Card") ****\(card.lastFour ?? "")"
                                )
                            }
                            WalletTrashCell {
                                Task { await repository.removeCard(card) }
                            }
                        }
                    }
                }
            }
            WalletAddCell(title: "Add A Debit Card") { onAddCardTapped?() }
        }
    }

    // MARK: - Empty state helper

    private func emptyStateText(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
            Text(subtitle)
        }
        .font(.blinker(size: 12))
        .foregroundColor(Color(hex: "#4C4744"))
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
