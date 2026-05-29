//
//  NetworkRewardsActivityRepositoryTests.swift
//  RewardsInfrastructureTests
//
//  The server now pre-merges grants and rewards-consuming investments and
//  paginates server-side, so the repository is a thin pass-through. These
//  tests pin (a) limit/page forwarding, (b) envelope round-trip into
//  `RewardActivityPage`, (c) item mapping via `RewardsActivityItemMapper`,
//  (d) `hasMore` semantics on partial / last / empty pages, and
//  (e) error propagation.
//

import CommonDTO
import CommonDomain
import XCTest
import Networking
import RewardsDomain
@testable import RewardsInfrastructure

@MainActor
final class NetworkRewardsActivityRepositoryTests: XCTestCase {

    func test_list_forwardsLimitAndPageToDataSource() async throws {
        // Arrange
        let dataSource = StubRewardsDataSource(activity: emptyActivity(page: 2, limit: 25))
        let repository = NetworkRewardsActivityRepository(dataSource: dataSource)

        // Act
        _ = try await repository.list(limit: 25, page: 2)

        // Assert
        XCTAssertEqual(dataSource.recordedLimit, 25)
        XCTAssertEqual(dataSource.recordedPage, 2)
    }

    func test_list_mapsEnvelopeFieldsToPage() async throws {
        // Arrange
        let dataSource = StubRewardsDataSource(
            activity: RewardsActivityResponse(
                items: [item(id: "g1", kind: .rewardEarned, status: .completed)],
                limit: 12,
                page: 1,
                totalCount: 1,
                totalPages: 1
            )
        )
        let repository = NetworkRewardsActivityRepository(dataSource: dataSource)

        // Act
        let page = try await repository.list(limit: 12, page: 1)

        // Assert
        XCTAssertEqual(page.page, 1)
        XCTAssertEqual(page.totalPages, 1)
        XCTAssertEqual(page.totalCount, 1)
        XCTAssertEqual(page.limit, 12)
        XCTAssertEqual(page.items.count, 1)
    }

    func test_list_mapsItemsOneToOneInOrder() async throws {
        // Arrange — two items in a specific order; the repository must
        // preserve that order (no client-side sorting).
        let earlier = Date(timeIntervalSince1970: 1_000)
        let later = Date(timeIntervalSince1970: 2_000)
        let dataSource = StubRewardsDataSource(
            activity: RewardsActivityResponse(
                items: [
                    item(id: "newer", kind: .rewardEarned, status: .completed, occurredAt: later),
                    item(id: "older", kind: .investment, status: .funded, occurredAt: earlier)
                ],
                limit: 12,
                page: 1,
                totalCount: 2,
                totalPages: 1
            )
        )
        let repository = NetworkRewardsActivityRepository(dataSource: dataSource)

        // Act
        let page = try await repository.list(limit: 12, page: 1)

        // Assert
        XCTAssertEqual(page.items.map(\.id), ["newer", "older"])
        XCTAssertEqual(page.items[0].kind, .earned)
        XCTAssertEqual(page.items[1].kind, .investmentApplied)
        XCTAssertEqual(page.items[1].status, .funded)
    }

    func test_list_lastPartialPage_hasMoreFalse() async throws {
        // Arrange — 7 total, limit 3, page 3 → 1 row, no more.
        let dataSource = StubRewardsDataSource(
            activity: RewardsActivityResponse(
                items: [item(id: "tail", kind: .rewardEarned, status: .completed)],
                limit: 3,
                page: 3,
                totalCount: 7,
                totalPages: 3
            )
        )
        let repository = NetworkRewardsActivityRepository(dataSource: dataSource)

        // Act
        let page = try await repository.list(limit: 3, page: 3)

        // Assert
        XCTAssertEqual(page.items.count, 1)
        XCTAssertFalse(page.hasMore, "page == totalPages must yield hasMore == false")
    }

    func test_list_emptyPage_hasMoreFalse() async throws {
        // Arrange
        let dataSource = StubRewardsDataSource(
            activity: RewardsActivityResponse(items: [], limit: 12, page: 1, totalCount: 0, totalPages: 0)
        )
        let repository = NetworkRewardsActivityRepository(dataSource: dataSource)

        // Act
        let page = try await repository.list(limit: 12, page: 1)

        // Assert
        XCTAssertTrue(page.items.isEmpty)
        XCTAssertFalse(page.hasMore, "totalPages == 0 must yield hasMore == false")
    }

    func test_list_propagatesDataSourceError() async {
        // Arrange
        let dataSource = StubRewardsDataSource(
            activity: emptyActivity(page: 1, limit: 12),
            activityError: StubError.boom
        )
        let repository = NetworkRewardsActivityRepository(dataSource: dataSource)

        // Act / Assert
        do {
            _ = try await repository.list(limit: 12, page: 1)
            XCTFail("Expected error to propagate from data source")
        } catch {
            XCTAssertEqual(error as? StubError, .boom)
        }
    }

    // MARK: - Fixtures

    private func emptyActivity(page: Int, limit: Int) -> RewardsActivityResponse {
        RewardsActivityResponse(items: [], limit: limit, page: page, totalCount: 0, totalPages: 0)
    }

    private func item(
        id: String,
        kind: RewardsActivityItemKind,
        status: RewardsActivityItemStatus,
        occurredAt: Date = Date(timeIntervalSince1970: 1_700_000_000)
    ) -> RewardsActivityItemResponse {
        RewardsActivityItemResponse(
            id: id,
            kind: kind,
            title: "t",
            amount: MoneyValue(minorAmount: 1_000, currency: "AED"),
            direction: .incoming,
            status: status,
            occurredAt: occurredAt,
            transactionId: UUID()
        )
    }
}

// MARK: - Stub data source

private enum StubError: Error, Equatable { case boom }

@MainActor
private final class StubRewardsDataSource: RewardsDataSource {
    private let activity: RewardsActivityResponse
    private let activityError: Error?
    private(set) var recordedLimit: Int?
    private(set) var recordedPage: Int?

    init(activity: RewardsActivityResponse, activityError: Error? = nil) {
        self.activity = activity
        self.activityError = activityError
    }

    func getMyRewards() async throws -> RewardsMeResponse {
        XCTFail("Unexpected call to getMyRewards")
        throw CancellationError()
    }

    func getRewardTransactions(limit: Int, page: Int) async throws -> RewardsActivityResponse {
        recordedLimit = limit
        recordedPage = page
        if let error = activityError { throw error }
        return activity
    }

    func getMilestones() async throws -> RewardsMilestonesResponse {
        XCTFail("Unexpected call to getMilestones")
        throw CancellationError()
    }
}
