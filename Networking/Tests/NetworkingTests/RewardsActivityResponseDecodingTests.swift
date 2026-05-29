//
//  RewardsActivityResponseDecodingTests.swift
//  NetworkingTests
//
//  Verifies the JSON-decoding contract for `RewardsActivityResponse` and
//  `RewardsActivityItemResponse` against fixtures shaped like the swagger
//  examples for the Arvo backend-core `GET /rewards/transactions` endpoint.
//

import XCTest
@testable import Networking

final class RewardsActivityResponseDecodingTests: XCTestCase {
    // MARK: - Helpers

    /// Decoder taken from the real endpoint so the test pins production
    /// decoding behaviour (ISO-8601 with fractional seconds, etc.).
    private var decoder: JSONDecoder { GetRewardTransactionsEndpoint().decoder }

    // MARK: - Envelope

    func test_decode_fullPage() throws {
        let json = """
        {
          "items": [
            {
              "id": "00000000-0000-0000-0000-000000000401",
              "kind": "REWARD_EARNED",
              "title": "Milestone reward",
              "amount": { "minorAmount": 15000, "currency": "AED" },
              "direction": "IN",
              "status": "COMPLETED",
              "occurredAt": "2026-05-20T14:35:00Z",
              "transactionId": "00000000-0000-0000-0000-000000000101"
            },
            {
              "id": "investment-2026-05-12-x9",
              "kind": "INVESTMENT",
              "title": "Marina Tower #303",
              "amount": { "minorAmount": 5000, "currency": "AED" },
              "direction": "OUT",
              "status": "FUNDED",
              "occurredAt": "2026-05-12T09:00:00.123Z",
              "transactionId": "00000000-0000-0000-0000-000000000202",
              "orderId": "00000000-0000-0000-0000-000000000303"
            }
          ],
          "limit": 12,
          "page": 1,
          "totalCount": 2,
          "totalPages": 1
        }
        """

        let response = try decoder.decode(RewardsActivityResponse.self, from: Data(json.utf8))

        XCTAssertEqual(response.limit, 12)
        XCTAssertEqual(response.page, 1)
        XCTAssertEqual(response.totalCount, 2)
        XCTAssertEqual(response.totalPages, 1)
        XCTAssertEqual(response.items.count, 2)

        let earned = response.items[0]
        XCTAssertEqual(earned.kind, .rewardEarned)
        XCTAssertEqual(earned.status, .completed)
        XCTAssertEqual(earned.amount.minorAmount, 15000)
        XCTAssertEqual(earned.direction, .incoming)

        let investment = response.items[1]
        XCTAssertEqual(investment.id, "investment-2026-05-12-x9", "non-UUID ids must decode as plain strings")
        XCTAssertEqual(investment.kind, .investment)
        XCTAssertEqual(investment.status, .funded)
        XCTAssertEqual(investment.direction, .outgoing)
        XCTAssertEqual(
            investment.orderId,
            UUID(uuidString: "00000000-0000-0000-0000-000000000303"),
            "orderId is the UUID to fetch the order with, distinct from the non-UUID id"
        )
    }

    /// A single malformed row (here: missing the required `transactionId`)
    /// must be skipped rather than failing the whole page — the rest of the
    /// feed still decodes and the envelope counts are preserved.
    func test_decode_skipsMalformedItem_keepsRest() throws {
        let json = """
        {
          "items": [
            {
              "id": "00000000-0000-0000-0000-000000000401",
              "kind": "REWARD_EARNED",
              "title": "Valid reward",
              "amount": { "minorAmount": 15000, "currency": "AED" },
              "direction": "IN",
              "status": "COMPLETED",
              "occurredAt": "2026-05-20T14:35:00Z",
              "transactionId": "00000000-0000-0000-0000-000000000101"
            },
            {
              "id": "00000000-0000-0000-0000-000000000402",
              "kind": "REWARD_EARNED",
              "title": "Missing transactionId",
              "amount": { "minorAmount": 5000, "currency": "AED" },
              "direction": "IN",
              "status": "PENDING",
              "occurredAt": "2026-05-21T09:00:00Z"
            }
          ],
          "limit": 12,
          "page": 1,
          "totalCount": 2,
          "totalPages": 1
        }
        """

        let response = try decoder.decode(RewardsActivityResponse.self, from: Data(json.utf8))

        XCTAssertEqual(response.items.count, 1, "the malformed row is dropped, the valid one survives")
        XCTAssertEqual(response.items.first?.id, "00000000-0000-0000-0000-000000000401")
        XCTAssertEqual(response.totalCount, 2, "envelope counts decode strictly, untouched by the dropped row")
    }

    func test_decode_emptyPage() throws {
        let json = """
        {
          "items": [],
          "limit": 12,
          "page": 1,
          "totalCount": 0,
          "totalPages": 0
        }
        """

        let response = try decoder.decode(RewardsActivityResponse.self, from: Data(json.utf8))

        XCTAssertTrue(response.items.isEmpty)
        XCTAssertEqual(response.totalCount, 0)
        XCTAssertEqual(response.totalPages, 0)
    }

    func test_decode_lastPartialPage() throws {
        let json = """
        {
          "items": [
            {
              "id": "g1",
              "kind": "REWARD_REFUNDED",
              "title": "Order cancelled",
              "amount": { "minorAmount": 1500, "currency": "AED" },
              "direction": "IN",
              "status": "REFUNDED",
              "occurredAt": "2026-04-01T00:00:00Z",
              "transactionId": "00000000-0000-0000-0000-000000000303"
            }
          ],
          "limit": 12,
          "page": 3,
          "totalCount": 25,
          "totalPages": 3
        }
        """

        let response = try decoder.decode(RewardsActivityResponse.self, from: Data(json.utf8))

        XCTAssertEqual(response.items.count, 1)
        XCTAssertEqual(response.page, 3)
        XCTAssertEqual(response.totalPages, 3, "last page must equal totalPages; consumers infer hasMore from page < totalPages")
        XCTAssertEqual(response.items[0].kind, .rewardRefunded)
        XCTAssertEqual(response.items[0].status, .refunded)
    }

    // MARK: - Enum coverage

    func test_decode_allKindValues() throws {
        let pairs: [(String, RewardsActivityItemKind)] = [
            ("REWARD_EARNED", .rewardEarned),
            ("REWARD_REFUNDED", .rewardRefunded),
            ("REWARD_SPENT", .rewardSpent),
            ("INVESTMENT", .investment)
        ]
        for (raw, expected) in pairs {
            let json = """
            {
              "id": "x",
              "kind": "\(raw)",
              "title": "t",
              "amount": { "minorAmount": 1, "currency": "AED" },
              "direction": "IN",
              "status": "COMPLETED",
              "occurredAt": "2026-01-01T00:00:00Z",
              "transactionId": "00000000-0000-0000-0000-000000000001"
            }
            """
            let item = try decoder.decode(RewardsActivityItemResponse.self, from: Data(json.utf8))
            XCTAssertEqual(item.kind, expected, "raw '\(raw)' must decode to \(expected)")
        }
    }

    func test_decode_allStatusValues() throws {
        let pairs: [(String, RewardsActivityItemStatus)] = [
            ("PENDING", .pending),
            ("FUNDED", .funded),
            ("COMPLETED", .completed),
            ("REFUNDED", .refunded)
        ]
        for (raw, expected) in pairs {
            let json = """
            {
              "id": "x",
              "kind": "REWARD_EARNED",
              "title": "t",
              "amount": { "minorAmount": 1, "currency": "AED" },
              "direction": "IN",
              "status": "\(raw)",
              "occurredAt": "2026-01-01T00:00:00Z",
              "transactionId": "00000000-0000-0000-0000-000000000001"
            }
            """
            let item = try decoder.decode(RewardsActivityItemResponse.self, from: Data(json.utf8))
            XCTAssertEqual(item.status, expected, "raw '\(raw)' must decode to \(expected)")
        }
    }

    func test_decode_allDirectionValues() throws {
        // Arrange
        let pairs: [(String, RewardsActivityDirection)] = [
            ("IN", .incoming),
            ("OUT", .outgoing)
        ]
        for (raw, expected) in pairs {
            let json = """
            {
              "id": "x",
              "kind": "REWARD_EARNED",
              "title": "t",
              "amount": { "minorAmount": 1, "currency": "AED" },
              "direction": "\(raw)",
              "status": "COMPLETED",
              "occurredAt": "2026-01-01T00:00:00Z",
              "transactionId": "00000000-0000-0000-0000-000000000001"
            }
            """
            // Act
            let item = try decoder.decode(RewardsActivityItemResponse.self, from: Data(json.utf8))
            // Assert
            XCTAssertEqual(item.direction, expected, "raw '\(raw)' must decode to \(expected)")
        }
    }

    func test_decode_occurredAtWithFractionalSeconds() throws {
        let json = """
        {
          "id": "x",
          "kind": "INVESTMENT",
          "title": "t",
          "amount": { "minorAmount": 1, "currency": "AED" },
          "direction": "OUT",
          "status": "FUNDED",
          "occurredAt": "2026-05-12T09:00:00.456Z",
          "transactionId": "00000000-0000-0000-0000-000000000001"
        }
        """
        let item = try decoder.decode(RewardsActivityItemResponse.self, from: Data(json.utf8))

        // Build the expected instant from explicit UTC components so the
        // assertion is independent of any specific decoder configuration —
        // if fractional seconds were silently truncated, this would fail.
        var components = DateComponents()
        components.timeZone = TimeZone(identifier: "UTC")
        components.year = 2026
        components.month = 5
        components.day = 12
        components.hour = 9
        components.minute = 0
        components.second = 0
        let wholeSecond = Calendar(identifier: .gregorian).date(from: components)!
        let expected = wholeSecond.addingTimeInterval(0.456)

        XCTAssertEqual(
            item.occurredAt.timeIntervalSince1970,
            expected.timeIntervalSince1970,
            accuracy: 0.001,
            "fractional-second timestamps must round-trip with millisecond precision"
        )
    }

    // MARK: - New fields

    func test_decode_rewardEarned_withAchievementReasonAndMilestone() throws {
        // Arrange — REWARD_EARNED row with reason=ACHIEVEMENT and a full milestone object.
        let json = """
        {
          "id": "00000000-0000-0000-0000-000000000501",
          "kind": "REWARD_EARNED",
          "title": "Cash Invested Tier 2",
          "amount": { "minorAmount": 20000, "currency": "AED" },
          "direction": "IN",
          "status": "COMPLETED",
          "occurredAt": "2026-05-25T10:00:00Z",
          "transactionId": "aabbccdd-0000-0000-0000-000000000001",
          "reason": "ACHIEVEMENT",
          "milestone": {
            "category": "CASH_INVESTED",
            "tier": 2,
            "name": "Silver Investor"
          }
        }
        """

        // Act
        let item = try decoder.decode(RewardsActivityItemResponse.self, from: Data(json.utf8))

        // Assert
        XCTAssertEqual(item.kind, .rewardEarned)
        XCTAssertEqual(item.reason, .achievement)
        XCTAssertNotNil(item.milestone)
        XCTAssertEqual(item.milestone?.category, .cashInvested)
        XCTAssertEqual(item.milestone?.tier, 2)
        XCTAssertEqual(item.milestone?.name, "Silver Investor")
        XCTAssertNil(item.investmentId, "investmentId must be absent on REWARD_EARNED items")
        XCTAssertNil(item.relatedProperties, "relatedProperties must be absent on REWARD_EARNED items")
        XCTAssertEqual(item.transactionId, UUID(uuidString: "aabbccdd-0000-0000-0000-000000000001"))
    }

    func test_decode_rewardRefunded_withRelatedPropertyAndInvestmentId() throws {
        // Arrange — REWARD_REFUNDED row carrying investmentId and relatedProperty.
        let json = """
        {
          "id": "00000000-0000-0000-0000-000000000601",
          "kind": "REWARD_REFUNDED",
          "title": "Refund — Marina Tower #303",
          "amount": { "minorAmount": 5000, "currency": "AED" },
          "direction": "IN",
          "status": "REFUNDED",
          "occurredAt": "2026-05-26T08:30:00Z",
          "transactionId": "ddccbbaa-0000-0000-0000-000000000002",
          "investmentId": "11223344-0000-0000-0000-000000000001",
          "relatedProperties": [
            {
              "id": "99887766-0000-0000-0000-000000000001",
              "name": "Marina Tower",
              "bedsCount": 2,
              "sqMeters": 85.5
            }
          ]
        }
        """

        // Act
        let item = try decoder.decode(RewardsActivityItemResponse.self, from: Data(json.utf8))

        // Assert
        XCTAssertEqual(item.kind, .rewardRefunded)
        XCTAssertEqual(item.direction, .incoming)
        XCTAssertEqual(item.investmentId, UUID(uuidString: "11223344-0000-0000-0000-000000000001"))
        let property = try XCTUnwrap(item.relatedProperties?.first)
        XCTAssertEqual(property.id, UUID(uuidString: "99887766-0000-0000-0000-000000000001"))
        XCTAssertEqual(property.name, "Marina Tower")
        XCTAssertEqual(property.bedsCount, 2)
        XCTAssertEqual(property.sqMeters, 85.5, accuracy: 0.001)
        XCTAssertNil(item.reason, "reason must be absent on REWARD_REFUNDED items")
        XCTAssertNil(item.milestone, "milestone must be absent on non-ACHIEVEMENT items")
        XCTAssertEqual(item.transactionId, UUID(uuidString: "ddccbbaa-0000-0000-0000-000000000002"))
    }
}
