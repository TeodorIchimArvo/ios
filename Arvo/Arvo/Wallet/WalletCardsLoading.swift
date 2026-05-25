//
//  WalletCardsLoading.swift
//  Arvo
//
//  Narrow abstraction so the wallet ViewModel can trigger a saved-cards
//  refresh without reaching for `WalletRepository.shared` directly.
//

import Foundation

@MainActor
protocol WalletCardsLoading {
    func loadCards() async
}

extension WalletRepository: WalletCardsLoading {}
