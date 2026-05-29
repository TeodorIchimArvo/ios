import XCTest
@testable import RewardsDomain

final class RewardActivityTests: XCTestCase {

    // MARK: - Identity

    func test_identity_whenSameId_activitiesAreEqual() {
        // Arrange
        let sharedId = UUID().uuidString
        let transactionId = UUID()
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        let first = RewardActivity(
            id: sharedId,
            kind: .earned,
            title: "Achievement Reward",
            occurredAt: date,
            amount: .zero,
            status: .completed,
            direction: .incoming,
            transactionId: transactionId
        )
        let second = RewardActivity(
            id: sharedId,
            kind: .earned,
            title: "Achievement Reward",
            occurredAt: date,
            amount: .zero,
            status: .completed,
            direction: .incoming,
            transactionId: transactionId
        )

        // Act + Assert
        XCTAssertEqual(first, second)
    }

    func test_identity_whenDifferentIds_activitiesAreNotEqual() {
        // Arrange
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        let first = RewardActivity(
            id: "id-a",
            kind: .earned,
            title: "Reward",
            occurredAt: date,
            amount: .zero,
            status: .completed,
            direction: .incoming,
            transactionId: UUID()
        )
        let second = RewardActivity(
            id: "id-b",
            kind: .earned,
            title: "Reward",
            occurredAt: date,
            amount: .zero,
            status: .completed,
            direction: .incoming,
            transactionId: UUID()
        )

        // Act + Assert
        XCTAssertNotEqual(first, second)
    }

    // MARK: - Milestone info

    func test_milestone_whenAchievementEarned_milestoneSurvivesRoundtrip() {
        // Arrange
        let milestoneInfo = RewardActivityMilestoneInfo(
            category: .propertyCount,
            tier: .tier2,
            name: "Second Property"
        )
        let activity = RewardActivity(
            id: "act-1",
            kind: .earned,
            title: "Second Property Milestone",
            occurredAt: Date(),
            amount: .zero,
            status: .completed,
            direction: .incoming,
            transactionId: UUID(),
            reason: .achievement,
            milestone: milestoneInfo
        )

        // Act + Assert
        XCTAssertEqual(activity.milestone?.category, .propertyCount)
        XCTAssertEqual(activity.milestone?.tier, .tier2)
        XCTAssertEqual(activity.milestone?.name, "Second Property")
        XCTAssertEqual(activity.reason, .achievement)
        XCTAssertTrue(activity.relatedProperties.isEmpty)
        XCTAssertNil(activity.investmentId)
    }

    // MARK: - Related property

    func test_relatedProperty_whenRefundedWithProperty_propertyDetailsSurviveRoundtrip() {
        // Arrange
        let propertyId = UUID()
        let relatedProperty = RewardActivityRelatedProperty(
            id: propertyId,
            name: "Bloom Heights",
            bedsCount: 2,
            sqMeters: 95.5
        )
        let investmentId = UUID()
        let activity = RewardActivity(
            id: "act-2",
            kind: .refunded,
            title: "Refund — Bloom Heights",
            occurredAt: Date(),
            amount: .zero,
            status: .refunded,
            direction: .incoming,
            transactionId: UUID(),
            relatedProperties: [relatedProperty],
            investmentId: investmentId
        )

        // Act + Assert
        XCTAssertEqual(activity.relatedProperties.first?.id, propertyId)
        XCTAssertEqual(activity.relatedProperties.first?.name, "Bloom Heights")
        XCTAssertEqual(activity.relatedProperties.first?.bedsCount, 2)
        XCTAssertEqual(activity.relatedProperties.first?.sqMeters, 95.5)
        XCTAssertEqual(activity.investmentId, investmentId)
        XCTAssertNil(activity.milestone)
        XCTAssertNil(activity.reason)
    }

    // MARK: - Spent kind

    func test_kind_spent_outgoingDirectionIsRepresentable() {
        // Arrange
        let activity = RewardActivity(
            id: "act-3",
            kind: .spent,
            title: "Rewards Spent",
            occurredAt: Date(),
            amount: .zero,
            status: .funded,
            direction: .outgoing,
            transactionId: UUID()
        )

        // Act + Assert
        XCTAssertEqual(activity.kind, .spent)
        XCTAssertEqual(activity.direction, .outgoing)
    }

    // MARK: - Direction

    func test_direction_incoming_isRepresentable() {
        // Arrange
        let activity = RewardActivity(
            id: "act-4",
            kind: .earned,
            title: "Referral Reward",
            occurredAt: Date(),
            amount: .zero,
            status: .completed,
            direction: .incoming,
            transactionId: UUID(),
            reason: .referral
        )

        // Act + Assert
        XCTAssertEqual(activity.direction, .incoming)
        XCTAssertEqual(activity.reason, .referral)
    }
}
