import XCTest
@testable import CommonDTO

final class MoneyValueTests: XCTestCase {
    func test_decodesSwaggerShape() throws {
        let json = #"{"minorAmount":15000,"currency":"AED"}"#.data(using: .utf8)!
        let decoded = try JSONDecoder().decode(MoneyValue.self, from: json)
        XCTAssertEqual(decoded, MoneyValue(minorAmount: 15_000, currency: "AED"))
    }

    func test_exchangedMoneyValue_decodes() throws {
        let json = #"""
        {"minorAmount":100000,"currency":"USD","exchanged":{"minorAmount":367000,"currency":"AED"}}
        """#.data(using: .utf8)!
        let decoded = try JSONDecoder().decode(ExchangedMoneyValue.self, from: json)
        XCTAssertEqual(decoded.minorAmount, 100_000)
        XCTAssertEqual(decoded.currency, "USD")
        XCTAssertEqual(decoded.exchanged.minorAmount, 367_000)
    }
}
