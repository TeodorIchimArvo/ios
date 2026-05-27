import XCTest
@testable import RewardsDomain

final class MilestoneCategoryTests: XCTestCase {
    func test_initBackendRaw_whenPropertiesInvested_mapsToPropertyCount() {
        // Arrange + Act
        let category = MilestoneCategory(backendRaw: "PROPERTIES_INVESTED")

        // Assert
        XCTAssertEqual(category, .propertyCount)
    }

    func test_initBackendRaw_whenReferrals_mapsToReferrals() {
        // Arrange + Act
        let category = MilestoneCategory(backendRaw: "REFERRALS")

        // Assert
        XCTAssertEqual(category, .referrals)
    }

    func test_initBackendRaw_whenCashInvested_mapsToCapitalTier() {
        // Arrange + Act
        let category = MilestoneCategory(backendRaw: "CASH_INVESTED")

        // Assert
        XCTAssertEqual(category, .capitalTier)
    }

    func test_initBackendRaw_whenUnknown_returnsNil() {
        // Arrange + Act
        let category = MilestoneCategory(backendRaw: "MYSTERY")

        // Assert
        XCTAssertNil(category)
    }
}
