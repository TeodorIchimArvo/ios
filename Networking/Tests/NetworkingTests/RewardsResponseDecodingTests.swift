//
//  RewardsResponseDecodingTests.swift
//  NetworkingTests
//
//  Verifies the JSON-decoding contract for `RewardsMeResponse` against
//  fixtures shaped like the swagger examples for the Arvo backend-core
//  `GET /rewards/me` endpoint.
//

import XCTest
@testable import Networking

final class RewardsResponseDecodingTests: XCTestCase {
    // MARK: - Helpers

    /// Decoder for the `GET /rewards/me` payload. Driven through the real
    /// endpoint so the test pins the actual production decoding contract
    /// rather than a hand-rolled duplicate.
    private var rewardsMeDecoder: JSONDecoder { GetMyRewardsEndpoint().decoder }

    // MARK: - RewardsMeResponse

    func test_rewardsMeResponse_decodesSwaggerLikeFixture() throws {
        let json = """
        {
          "availableRewardsBalance": { "minorAmount": 25000, "currency": "AED" },
          "expiry": { "expiresAt": "2027-01-15T00:00:00Z" },
          "referralCodes": [
            { "id": "00000000-0000-0000-0000-000000000301", "value": "ARVOABC123", "state": "ACTIVE" }
          ],
          "redeemedReferralCode": true,
          "referralSummary": {
            "pendingGrantCount": 2,
            "pendingAmount": { "minorAmount": 10000, "currency": "AED" },
            "completedGrantCount": 5,
            "completedAmount": { "minorAmount": 50000, "currency": "AED" }
          },
          "nextMilestones": [
            {
              "category": "REFERRALS",
              "tier": 2,
              "name": "Influencer",
              "thresholdCount": 10,
              "thresholdAmount": null,
              "currentCount": 7,
              "currentAmount": null,
              "rewardAmount": { "minorAmount": 100000, "currency": "AED" },
              "achieved": false
            }
          ]
        }
        """

        let response = try rewardsMeDecoder.decode(RewardsMeResponse.self, from: Data(json.utf8))

        XCTAssertEqual(response.availableRewardsBalance.minorAmount, 25000)
        XCTAssertEqual(response.availableRewardsBalance.currency, "AED")
        XCTAssertNotNil(response.expiry.expiresAt)
        XCTAssertEqual(response.referralCodes.count, 1)
        XCTAssertEqual(response.referralCodes[0].value, "ARVOABC123")
        XCTAssertEqual(response.referralCodes[0].state, .active)
        XCTAssertTrue(response.redeemedReferralCode)
        XCTAssertEqual(response.referralSummary.pendingGrantCount, 2)
        XCTAssertEqual(response.referralSummary.completedGrantCount, 5)
        XCTAssertEqual(response.referralSummary.completedAmount.minorAmount, 50000)
        XCTAssertEqual(response.nextMilestones.count, 1)
        XCTAssertEqual(response.nextMilestones[0].category, .referrals)
        XCTAssertEqual(response.nextMilestones[0].tier, 2)
        XCTAssertEqual(response.nextMilestones[0].currentCount, 7)
        XCTAssertFalse(response.nextMilestones[0].achieved)
    }

    func test_rewardsMeResponse_decodesNullExpiryAndEmptyNextMilestones() throws {
        let json = """
        {
          "availableRewardsBalance": { "minorAmount": 0, "currency": "AED" },
          "expiry": { "expiresAt": null },
          "referralCodes": [],
          "redeemedReferralCode": false,
          "referralSummary": {
            "pendingGrantCount": 0,
            "pendingAmount": { "minorAmount": 0, "currency": "AED" },
            "completedGrantCount": 0,
            "completedAmount": { "minorAmount": 0, "currency": "AED" }
          },
          "nextMilestones": []
        }
        """

        let response = try rewardsMeDecoder.decode(RewardsMeResponse.self, from: Data(json.utf8))

        XCTAssertNil(response.expiry.expiresAt)
        XCTAssertTrue(response.referralCodes.isEmpty)
        XCTAssertFalse(response.redeemedReferralCode)
        XCTAssertTrue(response.nextMilestones.isEmpty)
    }
}
