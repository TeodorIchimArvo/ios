//
//  WalletModels.swift
//  Arvo
//

import Foundation
import SwiftUI
import DesignSystem
import PaymentsDomain

// MARK: - Transaction Models
struct Transaction: Identifiable, Hashable {
    let description: String
    let status: TransactionStatus
    let amount: String
    let date: Date
    let iconType: TransactionType
    let transactionId: String
    let depositedFrom: String?
    let property: Property?

    /// Stable identity is the backend transaction id, not a random UUID, so
    /// list diffing / dedupe stays correct across pagination and refresh.
    var id: String { transactionId }

    static func == (lhs: Transaction, rhs: Transaction) -> Bool { lhs.transactionId == rhs.transactionId }
    func hash(into hasher: inout Hasher) { hasher.combine(transactionId) }
}

enum TransactionStatus: String, CaseIterable {
    case pending
    case completed
    case declined
    case failed
    case cancelled
    case reverted
    case deleted
    case refunded
    case partiallyFunded
    case awaitingPayment
    case funded

    var displayName: String {
        switch self {
        case .pending: return NSLocalizedString("wallet.tx.status.pending", comment: "")
        case .completed: return NSLocalizedString("wallet.tx.status.completed", comment: "")
        case .declined: return NSLocalizedString("wallet.tx.status.declined", comment: "")
        case .failed: return NSLocalizedString("wallet.tx.status.failed", comment: "")
        case .cancelled: return NSLocalizedString("wallet.tx.status.cancelled", comment: "")
        case .reverted: return NSLocalizedString("wallet.tx.status.reverted", comment: "")
        case .deleted: return NSLocalizedString("wallet.tx.status.deleted", comment: "")
        case .refunded: return NSLocalizedString("wallet.tx.status.refunded", comment: "")
        case .partiallyFunded: return NSLocalizedString("wallet.tx.status.partiallyFunded", comment: "")
        case .awaitingPayment: return NSLocalizedString("wallet.tx.status.awaitingPayment", comment: "")
        case .funded: return NSLocalizedString("wallet.tx.status.funded", comment: "")
        }
    }

    var badgeStyle: TransactionBadgeStyle {
        switch self {
        case .pending:
            return TransactionBadgeStyle(
                background: .stateAwayLighter,
                text: .stateAwayDark,
                dot: .stateAwayDark
            )
        case .completed:
            return TransactionBadgeStyle(
                background: .successLighter,
                text: .primaryGreen,
                dot: .primaryGreen
            )
        case .partiallyFunded, .refunded:
            return TransactionBadgeStyle(
                background: .white,
                text: .textDarkBrownGray,
                dot: .cardOutline
            )
        case .funded, .awaitingPayment, .cancelled, .declined, .failed, .reverted, .deleted:
            return TransactionBadgeStyle(
                background: .white,
                text: .textSub600,
                dot: .cardOutline
            )
        }
    }
}

struct TransactionBadgeStyle {
    let background: Color
    let text: Color
    let dot: Color
}

enum TransactionVisualCategory {
    case inflow
    case outflow
    case investment
}

enum TransactionType: String, CaseIterable {
    case deposit
    case withdrawal
    case rentPayment
    case investment
    case rewards
    case refund
    case distribution
    case fee

    var visualCategory: TransactionVisualCategory {
        switch self {
        case .investment: return .investment
        case .withdrawal, .fee: return .outflow
        case .deposit, .rentPayment, .rewards, .refund, .distribution: return .inflow
        }
    }

    var chipColors: (background: Color, glyph: Color) {
        switch visualCategory {
        case .inflow:
            return (.successLighter, .primaryGreen)
        case .outflow:
            return (.stateErrorLightest, .stateErrorBase)
        case .investment:
            return (.alertInformationBackground, .stateInformationBase)
        }
    }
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
