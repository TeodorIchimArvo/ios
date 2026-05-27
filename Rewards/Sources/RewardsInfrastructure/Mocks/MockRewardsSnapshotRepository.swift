//
//  MockRewardsSnapshotRepository.swift
//  RewardsInfrastructure
//
//  In-memory snapshot source for previews, tests, and any flow that
//  should run offline. Defaults to `RewardsSnapshot.empty` — zero AED, no
//  next milestones, no referral code (the empty-state the Rewards
//  landing screen shows for a brand-new user).
//

import Foundation
import RewardsDomain

public struct MockRewardsSnapshotRepository: RewardsSnapshotRepository {

    // MARK: - Properties

    private let stubbedSnapshot: RewardsSnapshot

    // MARK: - Lifecycle

    /// Creates the mock with the given snapshot.
    /// - Parameter snapshot: Snapshot to serve; defaults to `.empty`.
    public init(snapshot: RewardsSnapshot = .empty) {
        self.stubbedSnapshot = snapshot
    }

    // MARK: - RewardsSnapshotRepository

    /// Returns the stubbed rewards snapshot.
    public func snapshot() async throws -> RewardsSnapshot {
        stubbedSnapshot
    }
}
