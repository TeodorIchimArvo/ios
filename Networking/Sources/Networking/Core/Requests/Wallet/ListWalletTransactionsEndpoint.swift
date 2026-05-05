//
//  ListWalletTransactionsEndpoint.swift
//  Networking
//

import Foundation

/// `GET /api/v1/wallet/transactions?limit&page` — paginated wallet ledger.
public struct ListWalletTransactionsEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/api/v1/wallet/transactions"
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user
    public let query: [URLQueryItem]

    public init(limit: Int = 12, page: Int = 1) {
        self.query = [
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "page", value: String(page))
        ]
    }
}
