import XCTest
@testable import CommonDomain

final class AmountTests: XCTestCase {
    func test_zero_isAedZero() {
        XCTAssertEqual(Amount.zero, Amount(minorUnits: 0, currency: "AED"))
    }

    func test_majorUnitsValue_AED_dividesByHundred() {
        let amount = Amount(minorUnits: 12_345, currency: "AED")
        XCTAssertEqual(amount.majorUnitsValue, 123.45, accuracy: 0.0001)
    }

    func test_decimalPlaces_JPY_isZero() {
        XCTAssertEqual(Amount.decimalPlaces(forCurrency: "JPY"), 0)
    }

    func test_decimalPlaces_AED_isTwo() {
        XCTAssertEqual(Amount.decimalPlaces(forCurrency: "AED"), 2)
    }
}
