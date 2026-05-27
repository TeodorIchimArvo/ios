//
//  RewardsActivityItemMapperTests.swift
//  RewardsInfrastructureTests
//

import CommonDTO
import CommonDomain
import XCTest
import Networking
import RewardsDomain
@testable import RewardsInfrastructure

final class RewardsActivityItemMapperTests: XCTestCase {

    // MARK: - Kind

    func test_map_rewardEarnedKind_mapsToEarned() {
        XCTAssertEqual(map(kind: .rewardEarned).kind, .earned)
    }

    func test_map_rewardRefundedKind_mapsToRefunded() {
        XCTAssertEqual(map(kind: .rewardRefunded).kind, .refunded)
    }

    func test_map_investmentKind_mapsToInvestmentApplied() {
        XCTAssertEqual(map(kind: .investment).kind, .investmentApplied)
    }

    // MARK: - Status

    func test_map_pendingStatus_mapsToPending() {
        XCTAssertEqual(map(status: .pending).status, .pending)
    }

    func test_map_fundedStatus_mapsToFunded() {
        XCTAssertEqual(map(status: .funded).status, .funded)
    }

    func test_map_completedStatus_mapsToCompleted() {
        XCTAssertEqual(map(status: .completed).status, .completed)
    }

    func test_map_refundedStatus_mapsToRefunded() {
        XCTAssertEqual(map(status: .refunded).status, .refunded)
    }

    // MARK: - Fields

    func test_map_amountConvertedFromMoneyValue() {
        let dto = item(amount: MoneyValue(minorAmount: 12_345, currency: "AED"))
        let activity = RewardsActivityItemMapper.map(dto)
        XCTAssertEqual(activity.amount, Amount(minorUnits: 12_345, currency: "AED"))
    }

    func test_map_idPassedThroughAsString_includingNonUuid() {
        let activity = RewardsActivityItemMapper.map(item(id: "investment-2026-05-12-x9"))
        XCTAssertEqual(activity.id, "investment-2026-05-12-x9")
    }

    func test_map_titleAndOccurredAtPassedThrough() {
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        let dto = item(title: "Marina Tower #303", occurredAt: date)
        let activity = RewardsActivityItemMapper.map(dto)
        XCTAssertEqual(activity.title, "Marina Tower #303")
        XCTAssertEqual(activity.occurredAt, date)
    }

    // MARK: - Helpers

    private func map(kind: RewardsActivityItemKind) -> RewardActivity {
        RewardsActivityItemMapper.map(item(kind: kind))
    }

    private func map(status: RewardsActivityItemStatus) -> RewardActivity {
        RewardsActivityItemMapper.map(item(status: status))
    }

    private func item(
        id: String = "x",
        kind: RewardsActivityItemKind = .rewardEarned,
        title: String = "t",
        amount: MoneyValue = MoneyValue(minorAmount: 100, currency: "AED"),
        status: RewardsActivityItemStatus = .completed,
        occurredAt: Date = Date(timeIntervalSince1970: 1_700_000_000)
    ) -> RewardsActivityItemResponse {
        RewardsActivityItemResponse(
            id: id,
            kind: kind,
            title: title,
            amount: amount,
            status: status,
            occurredAt: occurredAt
        )
    }
}
