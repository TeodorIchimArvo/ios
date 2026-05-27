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
              "status": "COMPLETED",
              "occurredAt": "2026-05-20T14:35:00Z"
            },
            {
              "id": "investment-2026-05-12-x9",
              "kind": "INVESTMENT",
              "title": "Marina Tower #303",
              "amount": { "minorAmount": 5000, "currency": "AED" },
              "status": "FUNDED",
              "occurredAt": "2026-05-12T09:00:00.123Z"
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

        let investment = response.items[1]
        XCTAssertEqual(investment.id, "investment-2026-05-12-x9", "non-UUID ids must decode as plain strings")
        XCTAssertEqual(investment.kind, .investment)
        XCTAssertEqual(investment.status, .funded)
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
              "status": "REFUNDED",
              "occurredAt": "2026-04-01T00:00:00Z"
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
            ("INVESTMENT", .investment)
        ]
        for (raw, expected) in pairs {
            let json = """
            {
              "id": "x",
              "kind": "\(raw)",
              "title": "t",
              "amount": { "minorAmount": 1, "currency": "AED" },
              "status": "COMPLETED",
              "occurredAt": "2026-01-01T00:00:00Z"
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
              "status": "\(raw)",
              "occurredAt": "2026-01-01T00:00:00Z"
            }
            """
            let item = try decoder.decode(RewardsActivityItemResponse.self, from: Data(json.utf8))
            XCTAssertEqual(item.status, expected, "raw '\(raw)' must decode to \(expected)")
        }
    }

    func test_decode_occurredAtWithFractionalSeconds() throws {
        let json = """
        {
          "id": "x",
          "kind": "INVESTMENT",
          "title": "t",
          "amount": { "minorAmount": 1, "currency": "AED" },
          "status": "FUNDED",
          "occurredAt": "2026-05-12T09:00:00.456Z"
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
}
