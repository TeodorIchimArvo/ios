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
}

enum PortfolioNavigation: Hashable {
    case calculator
    case chart
}

enum RewardsNavigation: Hashable {
    // here have to be described children of rewards tab view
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
}
