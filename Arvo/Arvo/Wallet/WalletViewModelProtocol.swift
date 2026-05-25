//
//  WalletViewModelProtocol.swift
//  Arvo
//

import Foundation
import Networking

/// Read-intent surface the wallet screen binds against. Concrete
/// implementation is `WalletViewModel`; the protocol keeps the View
/// testable and decoupled from the composition root.
@MainActor
protocol WalletViewModelProtocol: ObservableObject {
    var transactions: [Transaction] { get }
    var isLoadingInitial: Bool { get }
    var isLoadingMore: Bool { get }
    var loadError: String? { get }
    var balance: Double { get }
    var rewardsBalance: Double { get }
    var kycStatus: KYCStatus? { get }
    var isVerified: Bool { get }
    var hasMoreTransactions: Bool { get }

    func loadInitial() async
    func loadNextPage() async
    func refresh() async
}
