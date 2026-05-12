//
//  MockWalletRepository.swift
//  Arvo
//
//  In-memory `WalletRepositoryProtocol` conformer used by SwiftUI previews
//  and tests. Lives under DEBUG so it never ships in Release builds.
//

#if DEBUG
import Foundation

@MainActor
final class MockWalletRepository: ObservableObject, WalletRepositoryProtocol {
    @Published var bankAccounts: [BankAccount]
    @Published var cards: [Card]

    init(bankAccounts: [BankAccount] = [], cards: [Card] = []) {
        self.bankAccounts = bankAccounts
        self.cards = cards
    }

    func loadCards() async {}

    func addBankAccount(_ account: BankAccount) {
        bankAccounts.append(account)
    }

    func removeBankAccount(_ account: BankAccount) {
        bankAccounts.removeAll { $0.id == account.id }
    }

    func removeCard(_ card: Card) async {
        cards.removeAll { $0.id == card.id }
    }
}
#endif
