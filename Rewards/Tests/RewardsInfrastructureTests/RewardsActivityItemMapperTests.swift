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

    func test_map_rewardSpentKind_mapsToSpent() {
        XCTAssertEqual(map(kind: .rewardSpent).kind, .spent)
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

    // MARK: - Direction

    func test_map_incomingDirection_mapsToIncoming() {
        // Arrange
        let dto = item(direction: .incoming)

        // Act
        let activity = RewardsActivityItemMapper.map(dto)

        // Assert
        XCTAssertEqual(activity.direction, .incoming)
    }

    func test_map_outgoingDirection_mapsToOutgoing() {
        // Arrange
        let dto = item(direction: .outgoing)

        // Act
        let activity = RewardsActivityItemMapper.map(dto)

        // Assert
        XCTAssertEqual(activity.direction, .outgoing)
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

    func test_map_transactionIdPassedThrough() {
        // Arrange
        let txId = UUID()
        let dto = item(transactionId: txId)

        // Act
        let activity = RewardsActivityItemMapper.map(dto)

        // Assert
        XCTAssertEqual(activity.transactionId, txId)
    }

    // MARK: - Reason + Milestone (REWARD_EARNED + ACHIEVEMENT)

    func test_map_rewardEarned_achievementReason_validMilestone_mapsMilestoneAndReason() {
        // Arrange
        let milestone = RewardsActivityMilestone(
            category: .propertiesInvested,
            tier: 2,
            name: "Portfolio Builder"
        )
        let dto = item(
            kind: .rewardEarned,
            reason: .achievement,
            milestone: milestone
        )

        // Act
        let activity = RewardsActivityItemMapper.map(dto)

        // Assert
        XCTAssertEqual(activity.reason, .achievement)
        let info = try! XCTUnwrap(activity.milestone)
        XCTAssertEqual(info.category, .propertyCount)
        XCTAssertEqual(info.tier, .tier2)
        XCTAssertEqual(info.name, "Portfolio Builder")
    }

    func test_map_rewardEarned_referralReason_mapsReason_nilMilestone() {
        // Arrange
        let dto = item(kind: .rewardEarned, reason: .referral)

        // Act
        let activity = RewardsActivityItemMapper.map(dto)

        // Assert
        XCTAssertEqual(activity.reason, .referral)
        XCTAssertNil(activity.milestone)
    }

    func test_map_rewardEarned_manualReason_mapsReason() {
        // Arrange
        let dto = item(kind: .rewardEarned, reason: .manual)

        // Act
        let activity = RewardsActivityItemMapper.map(dto)

        // Assert
        XCTAssertEqual(activity.reason, .manual)
    }

    func test_map_milestone_invalidTier_dropsToNil() {
        // Arrange
        let milestone = RewardsActivityMilestone(
            category: .cashInvested,
            tier: 99,
            name: "Unknown Tier"
        )
        let dto = item(kind: .rewardEarned, reason: .achievement, milestone: milestone)

        // Act
        let activity = RewardsActivityItemMapper.map(dto)

        // Assert
        XCTAssertNil(activity.milestone)
    }

    // MARK: - RelatedProperty + InvestmentId (REWARD_REFUNDED)

    func test_map_rewardRefunded_relatedPropertyAndInvestmentId_mappedCorrectly() {
        // Arrange
        let propertyId = UUID()
        let investmentId = UUID()
        let relatedProperty = RewardsActivityRelatedProperty(
            id: propertyId,
            name: "Palm Residences",
            bedsCount: 3,
            sqMeters: 185.5
        )
        let dto = item(
            kind: .rewardRefunded,
            investmentId: investmentId,
            relatedProperties: [relatedProperty]
        )

        // Act
        let activity = RewardsActivityItemMapper.map(dto)

        // Assert
        XCTAssertEqual(activity.investmentId, investmentId)
        let prop = try! XCTUnwrap(activity.relatedProperties.first)
        XCTAssertEqual(prop.id, propertyId)
        XCTAssertEqual(prop.name, "Palm Residences")
        XCTAssertEqual(prop.bedsCount, 3)
        XCTAssertEqual(prop.sqMeters, 185.5)
    }

    func test_map_nilOptionalFields_remainNil() {
        // Arrange
        let dto = item()

        // Act
        let activity = RewardsActivityItemMapper.map(dto)

        // Assert
        XCTAssertNil(activity.reason)
        XCTAssertNil(activity.milestone)
        XCTAssertTrue(activity.relatedProperties.isEmpty)
        XCTAssertNil(activity.investmentId)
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
        direction: RewardsActivityDirection = .incoming,
        status: RewardsActivityItemStatus = .completed,
        occurredAt: Date = Date(timeIntervalSince1970: 1_700_000_000),
        transactionId: UUID = UUID(),
        reason: RewardsActivityReason? = nil,
        milestone: RewardsActivityMilestone? = nil,
        orderId: UUID? = nil,
        investmentId: UUID? = nil,
        relatedProperties: [RewardsActivityRelatedProperty]? = nil
    ) -> RewardsActivityItemResponse {
        RewardsActivityItemResponse(
            id: id,
            kind: kind,
            title: title,
            amount: amount,
            direction: direction,
            status: status,
            occurredAt: occurredAt,
            transactionId: transactionId,
            orderId: orderId,
            reason: reason,
            milestone: milestone,
            investmentId: investmentId,
            relatedProperties: relatedProperties
        )
    }
}
