import XCTest
@testable import RewardsDomain

final class MilestoneProgressTests: XCTestCase {
    func test_ratio_whenHalfway_returnsHalf() {
        // Arrange
        let progress = MilestoneProgress(current: 5, target: 10, unit: .count)

        // Act
        let ratio = progress.ratio

        // Assert
        XCTAssertEqual(ratio, 0.5, accuracy: 0.0001)
    }

    func test_ratio_whenCurrentExceedsTarget_clampsToOne() {
        // Arrange
        let progress = MilestoneProgress(current: 25, target: 10, unit: .count)

        // Act
        let ratio = progress.ratio

        // Assert
        XCTAssertEqual(ratio, 1.0, accuracy: 0.0001)
    }

    func test_ratio_whenCurrentNegative_clampsToZero() {
        // Arrange
        let progress = MilestoneProgress(current: -3, target: 10, unit: .count)

        // Act
        let ratio = progress.ratio

        // Assert
        XCTAssertEqual(ratio, 0.0, accuracy: 0.0001)
    }

    func test_ratio_whenTargetZero_returnsZero() {
        // Arrange
        let progress = MilestoneProgress(current: 5, target: 0, unit: .count)

        // Act
        let ratio = progress.ratio

        // Assert
        XCTAssertEqual(ratio, 0.0, accuracy: 0.0001)
    }

    func test_isCompleted_whenCurrentEqualsTarget_returnsTrue() {
        // Arrange
        let progress = MilestoneProgress(current: 10, target: 10, unit: .count)

        // Act + Assert
        XCTAssertTrue(progress.isCompleted)
    }

    func test_isCompleted_whenCurrentJustBelowTarget_returnsFalse() {
        // Arrange
        let progress = MilestoneProgress(current: 9, target: 10, unit: .count)

        // Act + Assert
        XCTAssertFalse(progress.isCompleted)
    }
}
