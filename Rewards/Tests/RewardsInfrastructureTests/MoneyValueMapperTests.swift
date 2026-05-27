//
//  MoneyValueMapperTests.swift
//  RewardsInfrastructureTests
//

import CommonDTO
import CommonDomain
import XCTest
import Networking
import RewardsDomain
@testable import RewardsInfrastructure

final class MoneyValueMapperTests: XCTestCase {

    // MARK: - Forward (MoneyValue → Amount)

    func test_init_amountFromMoneyValue_forwardsMinorUnits() {
        // Arrange
        let money = MoneyValue(minorAmount: 1234, currency: "AED")

        // Act
        let amount = Amount(money)

        // Assert
        XCTAssertEqual(amount.minorUnits, 1234)
        XCTAssertEqual(amount.currency, "AED")
    }

    func test_init_amountFromMoneyValue_zeroMinorYieldsZero() {
        // Arrange
        let money = MoneyValue(minorAmount: 0, currency: "USD")

        // Act
        let amount = Amount(money)

        // Assert
        XCTAssertEqual(amount.minorUnits, 0)
        XCTAssertEqual(amount.currency, "USD")
    }

    func test_init_amountFromMoneyValue_preservesNonAedCurrency() {
        // Arrange
        let money = MoneyValue(minorAmount: 9_900, currency: "EUR")

        // Act
        let amount = Amount(money)

        // Assert
        XCTAssertEqual(amount.minorUnits, 9_900)
        XCTAssertEqual(amount.currency, "EUR")
    }

    // MARK: - Reverse (Amount → MoneyValue)

    func test_init_moneyValueFromAmount_forwardsMinorUnits() {
        // Arrange
        let amount = Amount(minorUnits: 1234, currency: "AED")

        // Act
        let money = MoneyValue(amount)

        // Assert
        XCTAssertEqual(money.minorAmount, 1234)
        XCTAssertEqual(money.currency, "AED")
    }

    // MARK: - Round trip

    func test_roundTrip_preservesValueAndCurrency() {
        // Arrange
        let cases: [(Int64, String)] = [
            (1234, "AED"),
            (100, "USD"),
            (0, "EUR"),
            (99, "GBP")
        ]

        for (minor, currency) in cases {
            let original = MoneyValue(minorAmount: minor, currency: currency)

            // Act
            let domain = Amount(original)
            let roundTripped = MoneyValue(domain)

            // Assert
            XCTAssertEqual(roundTripped.minorAmount, minor, "minorAmount mismatch for (\(minor), \(currency))")
            XCTAssertEqual(roundTripped.currency, currency, "currency mismatch for (\(minor), \(currency))")
        }
    }
}
