//
//  WalletModels.swift
//  Arvo
//

import Foundation
import PaymentsDomain

// MARK: - Transaction Models
struct Transaction: Identifiable, Hashable {
    let id = UUID()
    let description: String
    let status: TransactionStatus
    let amount: String
    let date: Date
    let iconType: TransactionType
    let transactionId: String
    let depositedFrom: String?
    let property: Property?

    static func == (lhs: Transaction, rhs: Transaction) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

enum TransactionStatus: String, CaseIterable {
    case pending = "Pending"
    case completed = "Completed"
}

enum TransactionType: String, CaseIterable {
    case deposit = "deposit"
    case withdrawal = "withdrawal"
    case rentPayment = "rentPayment"
}

struct TransactionGroup: Identifiable {
    let id = UUID()
    let month: String
    let year: Int
    let transactions: [Transaction]

    var displayName: String { month.uppercased() }
}

// MARK: - Property Models
struct Property: Identifiable {
    let id = UUID()
    let title: String
    let imageName: String
    let investmentAmount: String
    let monthlyRent: String
    let hasLeafIcon: Bool
}

// MARK: - Payment Method Models
struct PaymentMethod: Identifiable, Hashable {
    let id = UUID()
    let type: PaymentMethodType
    let displayName: String
    let icon: String

    enum PaymentMethodType {
        case card
        case bank
        case applePay
    }

    static func == (lhs: PaymentMethod, rhs: PaymentMethod) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

enum PaymentMethodCategory: CaseIterable {
    case applePay
    case savedCards
    case savedBanks
}

// MARK: - Card Model
//
// PCI scope: this struct holds *only* display metadata (brand + last 4 digits
// + expiry month/year). The cardholder's PAN and CVV are never read by app
// code — the Tap SDK tokenizes those fields out-of-process.
struct Card: Identifiable, Hashable {
    let id: UUID
    let brand: String?
    let lastFour: String?
    let expMonth: Int?
    let expYear: Int?

    var displayName: String {
        guard let lastFour else { return brand ?? "Card" }
        return "•••• \(lastFour)"
    }

    static func == (lhs: Card, rhs: Card) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

extension Card {
    init(savedCard: SavedCard) {
        self.id = savedCard.id
        self.brand = savedCard.brand?.displayName
        self.lastFour = savedCard.lastFour
        self.expMonth = savedCard.expMonth
        self.expYear = savedCard.expYear
    }
}

// MARK: - Bank Account Model
struct BankAccount: Identifiable, Hashable {
    let id = UUID()
    let accountName: String
    let country: String
    let currency: String
    let bankName: String
    let branchNumber: String
    let accountNumber: String
    let iban: String
    let swiftCode: String

    var displayName: String { "\(bankName) - \(accountNumber.suffix(4))" }

    static func == (lhs: BankAccount, rhs: BankAccount) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}
