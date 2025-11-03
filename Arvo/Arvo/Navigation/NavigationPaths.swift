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

    // Custom hashable implementation to handle PropertyCardModel
    func hash(into hasher: inout Hasher) {
        switch self {
        case .propertyDetails(let propertyCard):
            hasher.combine("propertyDetails")
            hasher.combine(propertyCard.id)
        }
    }

    static func == (lhs: PropertiesNavigation, rhs: PropertiesNavigation) -> Bool {
        switch (lhs, rhs) {
        case (.propertyDetails(let propertyCardA), .propertyDetails(let propertyCardB)):
            return propertyCardA.id == propertyCardB.id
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
    // here have to be described children of portfolio tab view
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
}
