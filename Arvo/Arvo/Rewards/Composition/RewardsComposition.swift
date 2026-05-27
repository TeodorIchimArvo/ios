//
//  RewardsComposition.swift
//  Arvo
//
//  Composition root for the rewards feature. Builds the dependency graph
//  once per session and hands ready-to-use use cases to the
//  `RewardsViewModel`. Mirrors `PaymentsComposition` — the only place in
//  the rewards stack where `.shared` instances are wired together.
//

import Foundation
import Networking
import RewardsDomain
import RewardsInfrastructure

@MainActor
final class RewardsComposition {
    static let shared = RewardsComposition()

    // MARK: - Wired graph

    private let snapshotRepository: RewardsSnapshotRepository
    private let activityRepository: RewardsActivityRepository
    private let milestonesRepository: MilestonesRepository

    private init() {
        // One data source shared between the three network repositories
        // so the test suite can stub one protocol instead of three.
        let dataSource = EdgeFunctionsRewardsDataSource()
        self.snapshotRepository = NetworkRewardsSnapshotRepository(dataSource: dataSource)
        self.activityRepository = NetworkRewardsActivityRepository(dataSource: dataSource)
        self.milestonesRepository = NetworkMilestonesRepository(dataSource: dataSource)
    }

    // MARK: - Use-case factories

    /// Backed by `GET /rewards/me`. Returns the user's balance, next
    /// milestones (for the carousel), and active referral code in one
    /// aggregate — three independent ports would each fire the same
    /// request, so they're consolidated server-side.
    func getRewardsSnapshotUseCase() -> GetRewardsSnapshotUseCase {
        DefaultGetRewardsSnapshotUseCase(repository: snapshotRepository)
    }

    func listRewardsActivityUseCase() -> ListRewardsActivityUseCase {
        DefaultListRewardsActivityUseCase(repository: activityRepository)
    }

    /// Backed by `GET /rewards/milestones`. The server returns the
    /// complete per-category grid with the user's current progress. Tier
    /// titles are localised at the presentation layer via
    /// `Localizable.strings` (`rewards.milestone.title.*`), so the design
    /// owns the user-facing copy. The wire `name` is the fallback when a
    /// localised key is missing.
    func listMilestonesUseCase() -> ListMilestonesUseCase {
        DefaultListMilestonesUseCase(repository: milestonesRepository)
    }
}
