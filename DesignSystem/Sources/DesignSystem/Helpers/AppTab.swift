//
//  AppTab.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

public enum AppTab: String, CaseIterable, Hashable {
    case properties = "Properties"
    case wallet = "Wallet"
    case portfolio = "Portfolio"
    case rewards = "Rewards"
    case accounts = "Accounts"

    var iconName: String {
        switch self {
        case .properties: return "home"
        case .wallet: return "wallet"
        case .portfolio: return "chart"
        case .rewards: return "award"
        case .accounts: return "user"
        }
    }
}
