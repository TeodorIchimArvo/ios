//
//  NetworkMilestonesRepository.swift
//  RewardsInfrastructure
//
//  `MilestonesRepository` backed by `GET /rewards/milestones`. Returns the
//  server-reported milestones verbatim — the server is the sole source for
//  the catalogue (titles, targets, rewards) and per-user progress, so this
//  adapter is a thin map-and-return.
//

import Foundation
import Networking
import RewardsDomain

public struct NetworkMilestonesRepository: MilestonesRepository {

    // MARK: - Properties

    private let dataSource: any RewardsDataSource

    // MARK: - Lifecycle

    /// Creates the repository over the given backend data source.
    public init(dataSource: any RewardsDataSource) {
        self.dataSource = dataSource
    }

    // MARK: - MilestonesRepository

    /// Fetches the per-category milestone grid and flattens it via
    /// `MilestoneMapper`. Unknown categories / tiers outside 1–4 are
    /// dropped (and logged in DEBUG).
    public func listMilestones() async throws -> [Milestone] {
        let response = try await dataSource.getMilestones()
        return MilestoneMapper.map(response)
    }
}
