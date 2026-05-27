//
//  NetworkRewardsSnapshotRepository.swift
//  RewardsInfrastructure
//
//  `RewardsSnapshotRepository` backed by `GET /rewards/me`. One wire call
//  feeds the spendable balance, the next-milestone carousel, and the
//  active referral code — all three were previously fetched by separate
//  ports, each hitting the same endpoint.
//

import Foundation
import Networking
import RewardsDomain

public struct NetworkRewardsSnapshotRepository: RewardsSnapshotRepository {

    // MARK: - Properties

    private let dataSource: any RewardsDataSource

    // MARK: - Lifecycle

    /// Creates the repository over the given backend data source.
    public init(dataSource: any RewardsDataSource) {
        self.dataSource = dataSource
    }

    // MARK: - RewardsSnapshotRepository

    /// Fetches the caller's full rewards snapshot.
    /// - Throws: Any error raised by `GET /rewards/me`.
    public func snapshot() async throws -> RewardsSnapshot {
        let response = try await dataSource.getMyRewards()
        return RewardsSnapshotMapper.map(response)
    }
}
