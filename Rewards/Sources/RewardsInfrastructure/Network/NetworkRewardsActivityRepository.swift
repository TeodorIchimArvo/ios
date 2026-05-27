//
//  NetworkRewardsActivityRepository.swift
//  RewardsInfrastructure
//
//  Server-paginated, server-merged rewards activity feed. The backend now
//  pre-merges reward grants ("earned" / "refunded") with rewards-consuming
//  property investments into one chronological list, so the repository is
//  a thin pass-through: forward the page request, map each row, fill in
//  the envelope. No client-side merge, sort, or pagination logic.
//

import Foundation
import Networking
import RewardsDomain

public struct NetworkRewardsActivityRepository: RewardsActivityRepository {

    // MARK: - Properties

    private let dataSource: any RewardsDataSource

    // MARK: - Lifecycle

    /// Creates the repository over the given backend data source.
    public init(dataSource: any RewardsDataSource) {
        self.dataSource = dataSource
    }

    // MARK: - RewardsActivityRepository

    /// Fetches one page of the rewards activity ledger.
    /// - Parameters:
    ///   - limit: Maximum rows per page; server clamps to 1...100.
    ///   - page: 1-based page index.
    /// - Returns: The requested page with envelope counts (`page`,
    ///   `totalPages`, `totalCount`, `limit`).
    /// - Throws: Any error raised by the backend call.
    public func list(limit: Int, page: Int) async throws -> RewardActivityPage {
        let response = try await dataSource.getRewardTransactions(limit: limit, page: page)
        return RewardActivityPage(
            items: response.items.map(RewardsActivityItemMapper.map),
            page: response.page,
            totalPages: response.totalPages,
            totalCount: response.totalCount,
            limit: response.limit
        )
    }
}
