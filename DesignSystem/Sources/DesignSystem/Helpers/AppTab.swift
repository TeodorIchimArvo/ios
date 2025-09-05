//
//  AppTab.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

public enum AppTab: String {
    case properties = "Properties"
    case wallet = "Wallet"
    case portfolio = "Portfolio"
    case rewards = "Rewards"
    
    var iconName: String {
        switch self {
        case .properties: return "home"
        case .wallet: return "wallet"
        case .portfolio: return "user"
        case .rewards: return "award"
        }
    }
}
