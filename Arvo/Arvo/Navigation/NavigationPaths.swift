//
//  NavigationPaths.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import DesignSystem
import Foundation

enum PropertiesNavigation: Hashable {
    case propertyDetails(propertyCard: PropertyCardModel)
    case cart

    // Custom hashable implementation to handle PropertyCardModel
    func hash(into hasher: inout Hasher) {
        switch self {
        case .propertyDetails(let propertyCard):
            hasher.combine("propertyDetails")
            hasher.combine(propertyCard.id)
        case .cart:
            hasher.combine("cart")
        }
    }

    static func == (lhs: PropertiesNavigation, rhs: PropertiesNavigation) -> Bool {
        switch (lhs, rhs) {
        case (.propertyDetails(let propertyCardA), .propertyDetails(let propertyCardB)):
            return propertyCardA.id == propertyCardB.id
        case (.cart, .cart):
            return true
        default:
            return false
        }
    }
}

enum WalletNavigation: Hashable {
    case transactionDetails(transaction: Transaction)
    case choosePaymentMethod
    case addCard
    case addBank
    case depositFunds
    case cart
    case rewards
    case orderInvestmentDetail(orderId: UUID, investmentId: UUID?)
}

enum PortfolioNavigation: Hashable {
    case calculator
    case chart
    case pendingInvestmentDetail
    case investmentDetail(investment: PortfolioInvestment)

    func hash(into hasher: inout Hasher) {
        switch self {
        case .calculator:
            hasher.combine("calculator")
        case .chart:
            hasher.combine("chart")
        case .pendingInvestmentDetail:
            hasher.combine("pendingInvestmentDetail")
        case .investmentDetail(let investment):
            hasher.combine("investmentDetail")
            hasher.combine(investment.id)
        }
    }

    static func == (lhs: PortfolioNavigation, rhs: PortfolioNavigation) -> Bool {
        switch (lhs, rhs) {
        case (.calculator, .calculator):
            return true
        case (.chart, .chart):
            return true
        case (.pendingInvestmentDetail, .pendingInvestmentDetail):
            return true
        case (.investmentDetail(let a), .investmentDetail(let b)):
            return a.id == b.id
        default:
            return false
        }
    }
}

enum AccountNavigation: Hashable {
    case logIn
    case signUp
    case forgotPassword
    case codeConfirmation
    case processing
    case termsAndConditions
    case testCountryPicker
    case currencySelection
    case kycSettings
}
