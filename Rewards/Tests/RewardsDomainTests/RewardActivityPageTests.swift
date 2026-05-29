import XCTest
@testable import RewardsDomain

final class RewardActivityPageTests: XCTestCase {
    func test_hasMore_whenPageBeforeLast_returnsTrue() {
        // Arrange
        let page = RewardActivityPage(items: [], page: 1, totalPages: 3, totalCount: 30, limit: 10)

        // Act + Assert
        XCTAssertTrue(page.hasMore)
    }

    func test_hasMore_whenOnLastPage_returnsFalse() {
        // Arrange
        let page = RewardActivityPage(items: [], page: 3, totalPages: 3, totalCount: 30, limit: 10)

        // Act + Assert
        XCTAssertFalse(page.hasMore)
    }

    func test_isEmpty_whenItemsEmpty_returnsTrue() {
        // Arrange
        let page = RewardActivityPage(items: [], page: 1, totalPages: 1, totalCount: 0, limit: 10)

        // Act + Assert
        XCTAssertTrue(page.isEmpty)
    }

    func test_isEmpty_whenItemsPresent_returnsFalse() {
        // Arrange
        let activity = RewardActivity(
            id: UUID().uuidString,
            kind: .earned,
            title: "Earned",
            occurredAt: Date(),
            amount: .zero,
            status: .completed,
            direction: .incoming,
            transactionId: UUID()
        )
        let page = RewardActivityPage(items: [activity], page: 1, totalPages: 1, totalCount: 1, limit: 10)

        // Act + Assert
        XCTAssertFalse(page.isEmpty)
    }
}
