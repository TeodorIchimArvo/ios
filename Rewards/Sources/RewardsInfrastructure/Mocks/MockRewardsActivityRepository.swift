//
//  MockRewardsActivityRepository.swift
//  RewardsInfrastructure
//
//  In-memory activity-feed source. Default list mirrors the six rows the
//  Figma design shows on the Rewards landing screen so previews exactly
//  match the spec. Clients can pass a custom list to drive edge cases
//  (empty state, single-row, all-refunded, multi-page).
//

import CommonDomain
import Foundation
import RewardsDomain

public struct MockRewardsActivityRepository: RewardsActivityRepository {

    // MARK: - Properties

    private let stubbedActivities: [RewardActivity]

    // MARK: - Lifecycle

    /// Creates the mock with the given activity fixture.
    /// - Parameter activities: Rows to serve; defaults to the six-row
    ///   Figma fixture.
    public init(activities: [RewardActivity] = MockRewardsActivityRepository.defaultActivities) {
        self.stubbedActivities = activities
    }

    // MARK: - RewardsActivityRepository

    /// Returns one page of the stubbed activity fixture. Pagination is
    /// done locally — `limit` and `page` are validated and applied to the
    /// in-memory list so previews/tests behave like the production
    /// (server-paginated) repository.
    /// - Parameters:
    ///   - limit: Maximum rows per page; must be greater than zero.
    ///   - page: 1-based page index; must be greater than zero.
    /// - Returns: The requested page with envelope counts.
    /// - Throws: `MockRewardsActivityRepositoryError.invalidPagination` for
    ///   non-positive `limit` or `page` arguments.
    public func list(limit: Int, page: Int) async throws -> RewardActivityPage {
        guard limit > 0, page > 0 else {
            throw MockRewardsActivityRepositoryError.invalidPagination
        }
        let totalCount = stubbedActivities.count
        let totalPages = totalCount == 0 ? 0 : (totalCount + limit - 1) / limit
        let startIndex = min((page - 1) * limit, totalCount)
        let endIndex = min(startIndex + limit, totalCount)
        let slice = Array(stubbedActivities[startIndex..<endIndex])
        return RewardActivityPage(
            items: slice,
            page: page,
            totalPages: totalPages,
            totalCount: totalCount,
            limit: limit
        )
    }

    // MARK: - Default fixture (matches Figma)

    public static let defaultActivities: [RewardActivity] = {
        let now = Date()
        let oneDay: TimeInterval = 86_400
        return [
            RewardActivity(
                id: UUID().uuidString,
                kind: .earned,
                title: "",
                occurredAt: now,
                amount: Amount(minorUnits: 35_000, currency: "AED"),
                status: .pending,
                direction: .incoming,
                transactionId: UUID()
            ),
            RewardActivity(
                id: UUID().uuidString,
                kind: .investmentApplied,
                title: "Marina Heights Tower",
                occurredAt: now.addingTimeInterval(-oneDay),
                amount: Amount(minorUnits: 36_700, currency: "AED"),
                status: .funded,
                direction: .outgoing,
                transactionId: UUID(),
                orderId: UUID()
            ),
            RewardActivity(
                id: UUID().uuidString,
                kind: .earned,
                title: "",
                occurredAt: now.addingTimeInterval(-2 * oneDay),
                amount: Amount(minorUnits: 15_000, currency: "AED"),
                status: .completed,
                direction: .incoming,
                transactionId: UUID()
            ),
            RewardActivity(
                id: UUID().uuidString,
                kind: .refunded,
                title: "",
                occurredAt: now.addingTimeInterval(-3 * oneDay),
                amount: Amount(minorUnits: 50_000, currency: "AED"),
                status: .refunded,
                direction: .incoming,
                transactionId: UUID()
            ),
            RewardActivity(
                id: UUID().uuidString,
                kind: .earned,
                title: "",
                occurredAt: now.addingTimeInterval(-4 * oneDay),
                amount: Amount(minorUnits: 15_000, currency: "AED"),
                status: .completed,
                direction: .incoming,
                transactionId: UUID()
            ),
            RewardActivity(
                id: UUID().uuidString,
                kind: .earned,
                title: "",
                occurredAt: now.addingTimeInterval(-5 * oneDay),
                amount: Amount(minorUnits: 15_000, currency: "AED"),
                status: .completed,
                direction: .incoming,
                transactionId: UUID()
            )
        ]
    }()
}

// MARK: - Errors

/// Errors thrown by `MockRewardsActivityRepository` for invalid input.
/// Production network repositories do not use this — they propagate the
/// underlying `URLError` / decoding error untouched.
public enum MockRewardsActivityRepositoryError: Error, Equatable, Sendable {
    /// Caller passed a non-positive `limit` or `page` to `list(limit:page:)`.
    case invalidPagination
}
