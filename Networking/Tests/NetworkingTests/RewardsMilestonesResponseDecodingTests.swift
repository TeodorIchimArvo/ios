//
//  RewardsMilestonesResponseDecodingTests.swift
//  NetworkingTests
//
//  Verifies the JSON-decoding contract for `RewardsMilestonesResponse`,
//  `MilestoneCategoryGroup`, and `MilestoneProgressResponse` against
//  fixtures shaped like the swagger examples for the Arvo backend-core
//  `GET /rewards/milestones` endpoint. The four-cell matrix for the
//  nullable `allOf`-wrapped `MoneyValue` fields is exercised explicitly so
//  the synthesised decoder's `decodeIfPresent` semantics are pinned.
//

import XCTest
@testable import Networking

final class RewardsMilestonesResponseDecodingTests: XCTestCase {
    // MARK: - Helpers

    private var decoder: JSONDecoder { GetRewardsMilestonesEndpoint().decoder }

    // MARK: - Full grid

    func test_decode_fullGrid() throws {
        let json = """
        {
          "categories": [
            {
              "category": "PROPERTIES_INVESTED",
              "tiers": [
                {
                  "category": "PROPERTIES_INVESTED",
                  "tier": 1,
                  "name": "Diversified",
                  "thresholdCount": 3,
                  "thresholdAmount": null,
                  "currentCount": 2,
                  "currentAmount": null,
                  "rewardAmount": { "minorAmount": 15000, "currency": "AED" },
                  "achieved": false
                }
              ]
            },
            {
              "category": "CASH_INVESTED",
              "tiers": [
                {
                  "category": "CASH_INVESTED",
                  "tier": 1,
                  "name": "Bronze",
                  "thresholdCount": null,
                  "thresholdAmount": { "minorAmount": 5000000, "currency": "AED" },
                  "currentCount": null,
                  "currentAmount": { "minorAmount": 1200000, "currency": "AED" },
                  "rewardAmount": { "minorAmount": 20000, "currency": "AED" },
                  "achieved": false
                }
              ]
            }
          ]
        }
        """

        let response = try decoder.decode(RewardsMilestonesResponse.self, from: Data(json.utf8))

        XCTAssertEqual(response.categories.count, 2)
        XCTAssertEqual(response.categories[0].category, .propertiesInvested)
        XCTAssertEqual(response.categories[0].tiers.first?.thresholdCount, 3)
        XCTAssertNil(response.categories[0].tiers.first?.thresholdAmount)
        XCTAssertEqual(response.categories[1].category, .cashInvested)
        XCTAssertEqual(response.categories[1].tiers.first?.thresholdAmount?.minorAmount, 5_000_000)
        XCTAssertNil(response.categories[1].tiers.first?.thresholdCount)
    }

    // MARK: - Nullable MoneyValue matrix (allOf-wrapped fields)

    /// `thresholdAmount` and `currentAmount` are `allOf`-wrapped optional
    /// `MoneyValue` in the spec. The synthesised `Codable` for Swift
    /// optionals uses `decodeIfPresent`, which handles all four shapes:
    /// missing key, explicit null, present-and-valid, mixed.
    func test_decode_nullableMoneyValueMatrix() throws {
        // Case A: both present
        let bothPresent = try decoder.decode(MilestoneProgressResponse.self, from: Data("""
        {
          "category": "CASH_INVESTED",
          "tier": 1,
          "name": "Bronze",
          "thresholdAmount": { "minorAmount": 100, "currency": "AED" },
          "currentAmount": { "minorAmount": 50, "currency": "AED" },
          "rewardAmount": { "minorAmount": 10, "currency": "AED" },
          "achieved": false
        }
        """.utf8))
        XCTAssertEqual(bothPresent.thresholdAmount?.minorAmount, 100)
        XCTAssertEqual(bothPresent.currentAmount?.minorAmount, 50)
        XCTAssertNil(bothPresent.thresholdCount)
        XCTAssertNil(bothPresent.currentCount)

        // Case B: both explicit null
        let bothNull = try decoder.decode(MilestoneProgressResponse.self, from: Data("""
        {
          "category": "REFERRALS",
          "tier": 1,
          "name": "Connector",
          "thresholdCount": 5,
          "thresholdAmount": null,
          "currentCount": 0,
          "currentAmount": null,
          "rewardAmount": { "minorAmount": 10, "currency": "AED" },
          "achieved": false
        }
        """.utf8))
        XCTAssertNil(bothNull.thresholdAmount)
        XCTAssertNil(bothNull.currentAmount)
        XCTAssertEqual(bothNull.thresholdCount, 5)

        // Case C: both missing keys entirely
        let bothMissing = try decoder.decode(MilestoneProgressResponse.self, from: Data("""
        {
          "category": "PROPERTIES_INVESTED",
          "tier": 2,
          "name": "Landlord",
          "thresholdCount": 5,
          "currentCount": 1,
          "rewardAmount": { "minorAmount": 35000, "currency": "AED" },
          "achieved": false
        }
        """.utf8))
        XCTAssertNil(bothMissing.thresholdAmount)
        XCTAssertNil(bothMissing.currentAmount)

        // Case D: mixed — threshold present, current null
        let mixed = try decoder.decode(MilestoneProgressResponse.self, from: Data("""
        {
          "category": "CASH_INVESTED",
          "tier": 1,
          "name": "Bronze",
          "thresholdAmount": { "minorAmount": 100, "currency": "AED" },
          "currentAmount": null,
          "rewardAmount": { "minorAmount": 10, "currency": "AED" },
          "achieved": false
        }
        """.utf8))
        XCTAssertEqual(mixed.thresholdAmount?.minorAmount, 100)
        XCTAssertNil(mixed.currentAmount)
    }

    // MARK: - Achievement category coverage

    func test_decode_allCategoryValues() throws {
        let pairs: [(String, AchievementCategory)] = [
            ("REFERRALS", .referrals),
            ("PROPERTIES_INVESTED", .propertiesInvested),
            ("CASH_INVESTED", .cashInvested)
        ]
        for (raw, expected) in pairs {
            let json = """
            {
              "category": "\(raw)",
              "tier": 1,
              "name": "x",
              "rewardAmount": { "minorAmount": 1, "currency": "AED" },
              "achieved": false
            }
            """
            let progress = try decoder.decode(MilestoneProgressResponse.self, from: Data(json.utf8))
            XCTAssertEqual(progress.category, expected, "raw '\(raw)' must decode to \(expected)")
        }
    }

    // MARK: - Achieved flag

    func test_decode_achievedTrue() throws {
        let json = """
        {
          "category": "REFERRALS",
          "tier": 4,
          "name": "Arvo Family",
          "thresholdCount": 40,
          "currentCount": 40,
          "rewardAmount": { "minorAmount": 400000, "currency": "AED" },
          "achieved": true
        }
        """
        let progress = try decoder.decode(MilestoneProgressResponse.self, from: Data(json.utf8))
        XCTAssertTrue(progress.achieved)
    }
}
