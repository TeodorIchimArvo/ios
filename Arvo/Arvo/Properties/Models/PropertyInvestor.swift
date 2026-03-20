//
//  PropertyInvestor.swift
//  Arvo
//
//  Created by Farid Shabonov on 15.03.2026.
//

import Foundation

struct PropertyInvestor: Identifiable {
    let id: UUID
    let avatarURL: String?

    init(id: UUID = UUID(), avatarURL: String? = nil) {
        self.id = id
        self.avatarURL = avatarURL
    }
}

// MARK: - Mock Data (Preview and Test Only)
#if DEBUG
    extension PropertyInvestor {
        /// 4 mock investors for funded/invested properties
        static let mockFundedInvestors: [PropertyInvestor] = [
            PropertyInvestor(avatarURL: "https://i.pravatar.cc/100?u=investor1"),
            PropertyInvestor(avatarURL: "https://i.pravatar.cc/100?u=investor2"),
            PropertyInvestor(avatarURL: "https://i.pravatar.cc/100?u=investor3"),
            PropertyInvestor(avatarURL: "https://i.pravatar.cc/100?u=investor4"),
        ]

        /// 5 mock investors for non-funded properties
        static let mockNonFundedInvestors: [PropertyInvestor] = [
            PropertyInvestor(avatarURL: "https://i.pravatar.cc/100?u=investor5"),
            PropertyInvestor(avatarURL: "https://i.pravatar.cc/100?u=investor6"),
            PropertyInvestor(avatarURL: "https://i.pravatar.cc/100?u=investor7"),
            PropertyInvestor(avatarURL: "https://i.pravatar.cc/100?u=investor8"),
            PropertyInvestor(avatarURL: "https://i.pravatar.cc/100?u=investor9"),
        ]
    }
#endif
