//
//  BackendCorePropertiesResponseTests.swift
//  NetworkingTests
//
//  Created by Farid Shabonov on 16.05.2026.
//
//  Pins the decoding contract for `BackendCorePropertiesListResponse` used by
//  `GET /properties` on the Arvo backend-core. The wrapper accepts:
//
//    * a bare JSON array
//    * `{"data": [...]}`
//    * `{"items": [...]}`
//    * `{"properties": [...]}`
//
//  Within any wrapper, individually malformed items are skipped so a single
//  bad row never aborts the whole list.
//

import XCTest
@testable import Networking

final class BackendCorePropertiesResponseTests: XCTestCase {
    // MARK: - Wrapper shapes

    func test_decode_bareArray() throws {
        let json = """
        [
          {"id": "00000000-0000-0000-0000-000000001001", "title": "Marina Studio"},
          {"id": "00000000-0000-0000-0000-000000001002", "title": "Downtown 1BR"}
        ]
        """
        let response = try decode(json)
        XCTAssertEqual(response.items.count, 2)
        XCTAssertEqual(response.items[0].title, "Marina Studio")
        XCTAssertEqual(response.items[1].title, "Downtown 1BR")
    }

    func test_decode_dataWrapper() throws {
        let json = """
        {"data": [{"id": "abc", "title": "Foo"}]}
        """
        let response = try decode(json)
        XCTAssertEqual(response.items.count, 1)
        XCTAssertEqual(response.items[0].id, "abc")
    }

    func test_decode_itemsWrapper() throws {
        let json = """
        {"items": [{"id": "abc", "title": "Foo"}]}
        """
        let response = try decode(json)
        XCTAssertEqual(response.items.count, 1)
        XCTAssertEqual(response.items[0].title, "Foo")
    }

    func test_decode_propertiesWrapper() throws {
        let json = """
        {"properties": [{"id": "abc", "title": "Foo"}]}
        """
        let response = try decode(json)
        XCTAssertEqual(response.items.count, 1)
    }

    func test_decode_unknownWrapper_yieldsEmptyList() throws {
        let json = """
        {"unexpected": "shape"}
        """
        let response = try decode(json)
        XCTAssertEqual(response.items.count, 0, "Unknown wrappers must decode to an empty list, not throw")
    }

    // MARK: - Per-item leniency

    func test_decode_bareArray_skipsMalformedItem() throws {
        // The second item has wrong type for `bedrooms` (string instead of Int).
        // The decoder must skip it instead of aborting the whole array.
        let json = """
        [
          {"id": "good", "title": "Valid"},
          {"id": "bad", "bedrooms": "two"},
          {"id": "alsoGood", "title": "Also valid"}
        ]
        """
        let response = try decode(json)
        XCTAssertEqual(response.items.count, 2)
        XCTAssertEqual(response.items.map(\.id), ["good", "alsoGood"])
    }

    func test_decode_dataWrapper_skipsMalformedItem() throws {
        let json = """
        {"data": [
          {"id": "good"},
          {"id": "bad", "bedrooms": "two"},
          {"id": "alsoGood"}
        ]}
        """
        let response = try decode(json)
        XCTAssertEqual(response.items.count, 2)
        XCTAssertEqual(response.items.map(\.id), ["good", "alsoGood"])
    }

    // MARK: - Field-level decoding

    func test_decode_allFieldsOptional_missingFieldsBecomeNil() throws {
        let json = """
        [{"id": "minimal"}]
        """
        let response = try decode(json)
        let item = try XCTUnwrap(response.items.first)
        XCTAssertEqual(item.id, "minimal")
        XCTAssertNil(item.title)
        XCTAssertNil(item.bedrooms)
        XCTAssertNil(item.purchasePrice)
        XCTAssertNil(item.location)
        XCTAssertNil(item.images)
    }

    // MARK: - Empty edge cases

    func test_decode_emptyBareArray() throws {
        let response = try decode("[]")
        XCTAssertEqual(response.items.count, 0)
    }

    func test_decode_emptyDataArray() throws {
        let response = try decode("""
        {"data": []}
        """)
        XCTAssertEqual(response.items.count, 0)
    }

    // MARK: - Real-world response shape

    /// Verbatim sample captured from the dev backend log. Pins that every
    /// nested-object branch (`purchasePrice.minorAmount`, `location.coords`,
    /// `location.city`, `location.area.id`, image-object array) decodes.
    func test_decode_liveBackendCoreShape_capturesNestedFields() throws {
        let json = """
        {
          "page": 1,
          "totalPages": 1,
          "items": [
            {
              "id": "00000000-0000-0000-0000-000000001002",
              "bedrooms": 2,
              "projectedAnnualGrossRentalAmount": {
                "currency": "AED",
                "exchanged": {"currency": "AED", "minorAmount": 16500000},
                "minorAmount": 16500000
              },
              "projectedAnnualRentalReturnPct": 0,
              "purchasePrice": {
                "currency": "AED",
                "exchanged": {"currency": "AED", "minorAmount": 230400000},
                "minorAmount": 230400000
              },
              "title": "Al Sufouh 2BR",
              "longDescription": "High-yield two-bedroom apartment.",
              "location": {
                "coords": {"lat": 25.1107, "lng": 55.1779},
                "city": "Dubai",
                "area": {
                  "projectedAnnualValueGrowthPct": 0.1,
                  "id": "cd3c9856-78e6-4310-8497-403c553bcfe8"
                }
              },
              "images": [
                {"url": "https://cdn.example.com/1.jpg", "width": 1080},
                {"url": "https://cdn.example.com/2.jpg", "width": 1080}
              ]
            }
          ]
        }
        """
        let response = try decode(json)
        XCTAssertEqual(response.items.count, 1)
        let first = try XCTUnwrap(response.items.first)

        XCTAssertEqual(first.title, "Al Sufouh 2BR")
        XCTAssertEqual(first.bedrooms, 2)
        XCTAssertEqual(first.longDescription, "High-yield two-bedroom apartment.")

        XCTAssertEqual(first.purchasePrice?.currency, "AED")
        XCTAssertEqual(first.purchasePrice?.minorAmount, 230_400_000)
        XCTAssertEqual(
            first.purchasePrice?.displayAmount,
            2_304_000.0,
            "minorAmount is in fils; displayAmount divides by 100"
        )

        XCTAssertEqual(first.projectedAnnualGrossRentalAmount?.minorAmount, 16_500_000)
        XCTAssertEqual(first.projectedAnnualRentalReturnPct, 0)

        XCTAssertEqual(first.location?.city, "Dubai")
        XCTAssertEqual(first.location?.coords?.lat, 25.1107)
        XCTAssertEqual(first.location?.coords?.lng, 55.1779)
        XCTAssertEqual(first.location?.area?.id, "cd3c9856-78e6-4310-8497-403c553bcfe8")
        XCTAssertEqual(first.location?.area?.projectedAnnualValueGrowthPct, 0.1)

        XCTAssertEqual(first.images?.count, 2)
        XCTAssertEqual(first.images?.first?.url, "https://cdn.example.com/1.jpg")
    }

    /// Backwards-compat: if the backend ever sends plain image strings instead
    /// of objects, `BackendCoreImage` must still decode.
    func test_decode_imagesAsBareStrings() throws {
        let json = """
        [{
          "id": "abc",
          "images": ["https://cdn.example.com/a.jpg", "https://cdn.example.com/b.jpg"]
        }]
        """
        let response = try decode(json)
        let item = try XCTUnwrap(response.items.first)
        XCTAssertEqual(item.images?.count, 2)
        XCTAssertEqual(item.images?.first?.url, "https://cdn.example.com/a.jpg")
        XCTAssertEqual(item.images?.last?.url, "https://cdn.example.com/b.jpg")
    }

    // MARK: - Currency-aware money decoding

    func test_money_displayAmount_AEDDividesByHundred() {
        let money = BackendCoreMoney(currency: "AED", minorAmount: 230_400_000, exchanged: nil)
        XCTAssertEqual(money.displayAmount, 2_304_000.0)
    }

    func test_money_displayAmount_JPYZeroDecimal() {
        let money = BackendCoreMoney(currency: "JPY", minorAmount: 1_500_000, exchanged: nil)
        XCTAssertEqual(money.displayAmount, 1_500_000.0, "JPY has no minor unit; minorAmount equals displayAmount")
    }

    func test_money_displayAmount_KWDThreeDecimal() {
        let money = BackendCoreMoney(currency: "KWD", minorAmount: 5_000, exchanged: nil)
        XCTAssertEqual(money.displayAmount, 5.0, "KWD has three minor units; divide by 1000")
    }

    func test_money_displayAmount_unknownCurrency_defaultsToHundred() {
        let money = BackendCoreMoney(currency: "ZZZ", minorAmount: 12_345, exchanged: nil)
        XCTAssertEqual(money.displayAmount, 123.45)
    }

    func test_money_displayAmount_nilCurrency_defaultsToHundred() {
        let money = BackendCoreMoney(currency: nil, minorAmount: 100, exchanged: nil)
        XCTAssertEqual(money.displayAmount, 1.0)
    }

    // MARK: - id is now non-optional — items without id are dropped

    func test_decode_itemWithoutId_isSkipped() throws {
        // The first item is missing `id`. The second has it. The lenient
        // decoder must skip the first and keep the second so `ForEach`
        // never collapses multiple "nil"-id rows into a single identity.
        let json = """
        [
          {"title": "Has no id"},
          {"id": "00000000-0000-0000-0000-000000001002", "title": "Has id"}
        ]
        """
        let response = try decode(json)
        XCTAssertEqual(response.items.count, 1)
        XCTAssertEqual(response.items.first?.id, "00000000-0000-0000-0000-000000001002")
    }

    // MARK: - Helpers

    private func decode(_ jsonString: String) throws -> BackendCorePropertiesListResponse {
        let data = try XCTUnwrap(jsonString.data(using: .utf8))
        return try JSONDecoder().decode(BackendCorePropertiesListResponse.self, from: data)
    }
}
