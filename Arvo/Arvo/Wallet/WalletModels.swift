//
//  WalletModels.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import Foundation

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
    
    static func == (lhs: Transaction, rhs: Transaction) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

enum TransactionStatus: String, CaseIterable {
    case pending = "Pending"
    case completed = "Completed"
}

enum TransactionType: String, CaseIterable {
    case deposit = "deposit" // Green left arrow
    case withdrawal = "withdrawal" // Orange right arrow
    case rentPayment = "rentPayment" // Grey stacked cylinders
}

struct TransactionGroup: Identifiable {
    let id = UUID()
    let month: String
    let year: Int
    let transactions: [Transaction]
    
    var displayName: String {
        return month.uppercased()
    }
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
    
    static func == (lhs: PaymentMethod, rhs: PaymentMethod) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

enum PaymentMethodCategory: CaseIterable {
    case applePay
    case savedCards
    case savedBanks
}
