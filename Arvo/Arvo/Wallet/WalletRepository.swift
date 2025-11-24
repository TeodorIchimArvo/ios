//
//  WalletRepository.swift
//  Arvo
//
//  Created by Krzysztof Kaczmarek on 17.11.2025.
//

import Foundation
import Combine

class WalletRepository: ObservableObject {
    static let shared = WalletRepository()
    
    @Published private(set) var cards: [Card] = []
    @Published private(set) var bankAccounts: [BankAccount] = []
    
    private init() {
        // Initialize with empty arrays
        // In a real app, you might load saved data from UserDefaults or a database
    }
    
    // MARK: - Card Management
    
    func addCard(_ card: Card) {
        cards.append(card)
    }
    
    func removeCard(_ card: Card) {
        cards.removeAll { $0.id == card.id }
    }
    
    func removeCard(at index: Int) {
        guard index < cards.count else { return }
        cards.remove(at: index)
    }
    
    // MARK: - Bank Account Management
    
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
