//
//  NetworkMilestonesRepositoryTests.swift
//  RewardsInfrastructureTests
//

import CommonDTO
import CommonDomain
import XCTest
import Networking
import RewardsDomain
@testable import RewardsInfrastructure

@MainActor
final class NetworkMilestonesRepositoryTests: XCTestCase {

    func test_listMilestones_callsDataSource() async throws {
        let dataSource = StubMilestonesDataSource(milestones: emptyResponse())
        let repository = NetworkMilestonesRepository(dataSource: dataSource)

        _ = try await repository.listMilestones()

        XCTAssertEqual(dataSource.callCount, 1)
    }

    func test_listMilestones_flattensCategoriesInBackendOrder() async throws {
        let dataSource = StubMilestonesDataSource(milestones: RewardsMilestonesResponse(categories: [
            MilestoneCategoryGroup(category: .referrals, tiers: [
                tier(category: .referrals, tier: 1),
                tier(category: .referrals, tier: 2)
            ]),
            MilestoneCategoryGroup(category: .propertiesInvested, tiers: [
                tier(category: .propertiesInvested, tier: 1)
            ])
        ]))
        let repository = NetworkMilestonesRepository(dataSource: dataSource)

        let result = try await repository.listMilestones()

        XCTAssertEqual(result.count, 3)
        XCTAssertEqual(result.map(\.category), [.referrals, .referrals, .propertyCount])
        XCTAssertEqual(result.map(\.tier), [.tier1, .tier2, .tier1])
    }

    func test_listMilestones_propagatesError() async {
        let dataSource = StubMilestonesDataSource(milestones: emptyResponse(), error: StubError.boom)
        let repository = NetworkMilestonesRepository(dataSource: dataSource)

        do {
            _ = try await repository.listMilestones()
            XCTFail("Expected error to propagate")
        } catch {
            XCTAssertEqual(error as? StubError, .boom)
        }
    }

    // MARK: - Helpers

    private func emptyResponse() -> RewardsMilestonesResponse {
        RewardsMilestonesResponse(categories: [])
    }

    private func tier(category: AchievementCategory, tier: Int) -> MilestoneProgressResponse {
        MilestoneProgressResponse(
            category: category,
            tier: tier,
            name: "Tier \(tier)",
            thresholdCount: 5,
            thresholdAmount: nil,
            currentCount: 0,
            currentAmount: nil,
            rewardAmount: MoneyValue(minorAmount: 1, currency: "AED"),
            achieved: false
        )
    }
}

private enum StubError: Error, Equatable { case boom }

@MainActor
private final class StubMilestonesDataSource: RewardsDataSource {
    private let milestones: RewardsMilestonesResponse
    private let error: Error?
    private(set) var callCount = 0

    init(milestones: RewardsMilestonesResponse, error: Error? = nil) {
        self.milestones = milestones
        self.error = error
    }

    func getMyRewards() async throws -> RewardsMeResponse {
        XCTFail("Unexpected call to getMyRewards")
        throw CancellationError()
    }

    func getRewardTransactions(limit: Int, page: Int) async throws -> RewardsActivityResponse {
        XCTFail("Unexpected call to getRewardTransactions")
        throw CancellationError()
    }

    func getMilestones() async throws -> RewardsMilestonesResponse {
        callCount += 1
        if let error { throw error }
        return milestones
    }
}
