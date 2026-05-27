//
//  GetRewardTransactionsEndpoint.swift
//  Networking
//

import Foundation

/// `GET /rewards/transactions?limit&page` — returns the authenticated
/// user's paginated rewards activity feed (grants + rewards-consuming
/// investments, merged server-side, chronological descending).
///
/// Per spec, `limit` is clamped to `1...100` and `page` is 1-based. Out-of-
/// range values would otherwise surface as opaque server 4xx — the init
/// fails fast instead so the bug is caught at the call site.
public struct GetRewardTransactionsEndpoint: RequestType {
    /// Validated boundaries from the OpenAPI spec.
    public static let allowedLimit: ClosedRange<Int> = 1...100
    public static let minPage: Int = 1

    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/rewards/transactions"
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user
    public let query: [URLQueryItem]

    public init(limit: Int = 12, page: Int = 1) {
        precondition(
            Self.allowedLimit.contains(limit),
            "GetRewardTransactionsEndpoint: limit must be in \(Self.allowedLimit), got \(limit)"
        )
        precondition(
            page >= Self.minPage,
            "GetRewardTransactionsEndpoint: page must be >= \(Self.minPage), got \(page)"
        )
        self.query = [
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "page", value: String(page))
        ]
    }
}
