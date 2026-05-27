//
//  RewardsDataSource.swift
//  RewardsInfrastructure
//
//  Thin protocol over the rewards-relevant subset of `EdgeFunctionsService`.
//  Exists purely to make the network-backed repositories testable: the
//  real service is a `@MainActor` singleton tied to global state, which
//  is hard to stand in for in unit tests, so each repository depends on
//  this protocol instead. The default `EdgeFunctionsRewardsDataSource`
//  implementation just forwards to the singleton.
//

import Foundation
import Networking

/// Minimal seam over the backend endpoints the rewards repositories need.
/// Marked `@MainActor` to match `EdgeFunctionsService`'s actor isolation
/// so the default forwarding implementation can call straight through.
@MainActor
public protocol RewardsDataSource: Sendable {
    /// Fetches the caller's full rewards snapshot (balance, expiry,
    /// referral codes, counters, and next milestones).
    func getMyRewards() async throws -> RewardsMeResponse
    /// Fetches one page of the caller's rewards activity feed (grants +
    /// rewards-consuming investments, merged server-side).
    /// - Parameters:
    ///   - limit: Maximum rows per page; server clamps to 1...100.
    ///   - page: 1-based page index.
    func getRewardTransactions(limit: Int, page: Int) async throws -> RewardsActivityResponse
    /// Fetches the full milestone grid (every active tier per category)
    /// with the caller's current progress and achieved status.
    func getMilestones() async throws -> RewardsMilestonesResponse
}

/// Production adapter: forwards to the shared `EdgeFunctionsService`.
/// The designated initializer defaults to the singleton so composition
/// roots can construct it with no arguments, while tests can still inject
/// a substitute service.
@MainActor
public struct EdgeFunctionsRewardsDataSource: RewardsDataSource {

    // MARK: - Properties

    private let edgeFunctions: EdgeFunctionsService

    // MARK: - Lifecycle

    /// Creates the adapter over the given edge-functions service.
    /// - Parameter edgeFunctions: Backend façade to forward to; defaults
    ///   to the shared singleton (the enclosing struct's `@MainActor`
    ///   isolation covers the init too).
    public init(edgeFunctions: EdgeFunctionsService = .shared) {
        self.edgeFunctions = edgeFunctions
    }

    // MARK: - RewardsDataSource

    /// Fetches the caller's full rewards snapshot.
    public func getMyRewards() async throws -> RewardsMeResponse {
        try await edgeFunctions.getMyRewards()
    }

    /// Fetches one page of the caller's rewards activity feed.
    public func getRewardTransactions(limit: Int, page: Int) async throws -> RewardsActivityResponse {
        try await edgeFunctions.getRewardTransactions(limit: limit, page: page)
    }

    /// Fetches the per-category milestone grid.
    public func getMilestones() async throws -> RewardsMilestonesResponse {
        try await edgeFunctions.getMilestones()
    }
}
