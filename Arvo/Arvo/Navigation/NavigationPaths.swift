//
//  NavigationPaths.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import Foundation

enum PropertiesNavigation: Hashable {
    case propertyDetails(propertyId: String)
}

enum WalletNavigation: Hashable {
    // here have to be described children of wallet tab view
}

enum PortfolioNavigation: Hashable {
    // here have to be described children of portfolio tab view
}

enum AccountsNavigation: Hashable {
    // here have to be described children of accounts tab view
}

enum RewardsNavigation: Hashable {
    // here have to be described children of rewards tab view
}
