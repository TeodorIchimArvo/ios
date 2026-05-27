//
//  NetworkRewardsSnapshotRepositoryTests.swift
//  RewardsInfrastructureTests
//
//  Verifies the snapshot projection: balance + nextMilestones + active
//  referral code, all from one `/rewards/me` call. Consolidating the
//  three previously-independent ports is what removed the duplicate wire
//  call from every Rewards-tab load.
//

import CommonDTO
import CommonDomain
import XCTest
import Networking
import RewardsDomain
@testable import RewardsInfrastructure

@MainActor
final class NetworkRewardsSnapshotRepositoryTests: XCTestCase {

    func test_snapshot_projectsAmount() async throws {
        let dataSource = StubSnapshotDataSource(snapshot: snapshotResponse(
            balanceMinor: 25_000,
            nextMilestones: [],
            referralCodes: []
        ))
        let repository = NetworkRewardsSnapshotRepository(dataSource: dataSource)

        let snapshot = try await repository.snapshot()

        XCTAssertEqual(snapshot.amount, Amount(minorUnits: 25_000, currency: "AED"))
    }

    func test_snapshot_projectsNextMilestonesThroughMapper() async throws {
        let dataSource = StubSnapshotDataSource(snapshot: snapshotResponse(
            balanceMinor: 0,
            nextMilestones: [
                MilestoneProgressResponse(
                    category: .referrals,
                    tier: 2,
                    name: "Influencer",
                    thresholdCount: 10,
                    thresholdAmount: nil,
                    currentCount: 7,
                    currentAmount: nil,
                    rewardAmount: MoneyValue(minorAmount: 100_000, currency: "AED"),
                    achieved: false
                )
            ],
            referralCodes: []
        ))
        let repository = NetworkRewardsSnapshotRepository(dataSource: dataSource)

        let snapshot = try await repository.snapshot()

        XCTAssertEqual(snapshot.nextMilestones.count, 1)
        let milestone = try XCTUnwrap(snapshot.nextMilestones.first)
        XCTAssertEqual(milestone.category, .referrals)
        XCTAssertEqual(milestone.tier, .tier2)
        XCTAssertEqual(milestone.progress.current, 7)
        XCTAssertEqual(milestone.status, .inProgress)
    }

    func test_snapshot_dropsUnknownCategoriesAndTiers() async throws {
        let dataSource = StubSnapshotDataSource(snapshot: snapshotResponse(
            balanceMinor: 0,
            nextMilestones: [
                MilestoneProgressResponse(
                    category: .referrals,
                    tier: 99,
                    name: "Outlier",
                    thresholdCount: 1, thresholdAmount: nil,
                    currentCount: 0, currentAmount: nil,
                    rewardAmount: MoneyValue(minorAmount: 1, currency: "AED"),
                    achieved: false
                )
            ],
            referralCodes: []
        ))
        let repository = NetworkRewardsSnapshotRepository(dataSource: dataSource)

        let snapshot = try await repository.snapshot()

        XCTAssertTrue(snapshot.nextMilestones.isEmpty)
    }

    func test_snapshot_picksFirstActiveReferralCode() async throws {
        let active1 = ReferralCodeResponse(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000A01")!,
            value: "ARVOABC",
            state: .active
        )
        let active2 = ReferralCodeResponse(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000A02")!,
            value: "ARVOXYZ",
            state: .active
        )
        let deleted = ReferralCodeResponse(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000A03")!,
            value: "OLDONE",
            state: .deleted
        )
        let dataSource = StubSnapshotDataSource(snapshot: snapshotResponse(
            balanceMinor: 0,
            nextMilestones: [],
            referralCodes: [deleted, active1, active2]
        ))
        let repository = NetworkRewardsSnapshotRepository(dataSource: dataSource)

        let snapshot = try await repository.snapshot()

        let code = try XCTUnwrap(snapshot.referralCode)
        XCTAssertEqual(code.value, "ARVOABC", "first ACTIVE code in backend order wins")
        XCTAssertTrue(code.isActive)
    }

    func test_snapshot_noActiveReferralCode_returnsNil() async throws {
        let deleted = ReferralCodeResponse(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000A04")!,
            value: "DEAD",
            state: .deleted
        )
        let dataSource = StubSnapshotDataSource(snapshot: snapshotResponse(
            balanceMinor: 0,
            nextMilestones: [],
            referralCodes: [deleted]
        ))
        let repository = NetworkRewardsSnapshotRepository(dataSource: dataSource)

        let snapshot = try await repository.snapshot()

        XCTAssertNil(snapshot.referralCode)
    }

    // MARK: - Helpers

    private func snapshotResponse(
        balanceMinor: Int64,
        nextMilestones: [MilestoneProgressResponse],
        referralCodes: [ReferralCodeResponse]
    ) -> RewardsMeResponse {
        let zero = MoneyValue(minorAmount: 0, currency: "AED")
        return RewardsMeResponse(
            availableRewardsBalance: MoneyValue(minorAmount: balanceMinor, currency: "AED"),
            expiry: RewardsExpirySummaryResponse(expiresAt: nil),
            referralCodes: referralCodes,
            redeemedReferralCode: false,
            referralSummary: ReferralRewardSummaryResponse(
                pendingGrantCount: 0,
                pendingAmount: zero,
                completedGrantCount: 0,
                completedAmount: zero
            ),
            nextMilestones: nextMilestones
        )
    }
}

@MainActor
private final class StubSnapshotDataSource: RewardsDataSource {
    private let stub: RewardsMeResponse

    init(snapshot: RewardsMeResponse) { self.stub = snapshot }

    func getMyRewards() async throws -> RewardsMeResponse { stub }

    func getRewardTransactions(limit: Int, page: Int) async throws -> RewardsActivityResponse {
        XCTFail("getRewardTransactions called from snapshot repository tests")
        throw CancellationError()
    }

    func getMilestones() async throws -> RewardsMilestonesResponse {
        XCTFail("getMilestones called from snapshot repository tests")
        throw CancellationError()
    }
}
