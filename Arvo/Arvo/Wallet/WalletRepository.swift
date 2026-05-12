//
//  WalletRepository.swift
//  Arvo
//

import Foundation
import Combine
import PaymentsDomain

/// Surface used by views that read the wallet's saved cards and banks.
/// Conforming types must be `ObservableObject` so SwiftUI can drive view
/// updates from `@Published` fields.
@MainActor
protocol WalletRepositoryProtocol: ObservableObject {
    var bankAccounts: [BankAccount] { get }
    var cards: [Card] { get }

    func loadCards() async
    func addBankAccount(_ account: BankAccount)
    func removeBankAccount(_ account: BankAccount)
    func removeCard(_ card: Card) async
}

@MainActor
final class WalletRepository: WalletRepositoryProtocol {
    static let shared = WalletRepository(
        listSavedCards: PaymentsComposition.shared.listSavedCardsUseCase(),
        deleteSavedCard: PaymentsComposition.shared.deleteSavedCardUseCase()
    )

    @Published private(set) var cards: [Card] = []
    @Published private(set) var bankAccounts: [BankAccount] = []
    @Published private(set) var isLoadingCards: Bool = false

    private let listSavedCards: ListSavedCardsUseCase
    private let deleteSavedCard: DeleteSavedCardUseCase

    init(
        listSavedCards: ListSavedCardsUseCase,
        deleteSavedCard: DeleteSavedCardUseCase
    ) {
        self.listSavedCards = listSavedCards
        self.deleteSavedCard = deleteSavedCard
    }

    // MARK: - Card Management (backend-backed)

    func loadCards() async {
        isLoadingCards = true
        defer { isLoadingCards = false }
        do {
            let saved = try await listSavedCards.execute()
            cards = saved.map(Card.init(savedCard:))
        } catch {
            cards = []
        }
    }

    func removeCard(_ card: Card) async {
        try? await deleteSavedCard.execute(id: card.id)
        await loadCards()
    }

    // MARK: - Bank Account Management (still local — Add Bank flow unchanged on this branch)

    func addBankAccount(_ bankAccount: BankAccount) {
        bankAccounts.append(bankAccount)
    }

    func removeBankAccount(_ bankAccount: BankAccount) {
        bankAccounts.removeAll { $0.id == bankAccount.id }
    }

    func removeBankAccount(at index: Int) {
        guard index < bankAccounts.count else { return }
        bankAccounts.remove(at: index)
    }
}
