//
//  JSONDecoderISO8601Tests.swift
//  NetworkingTests
//
//  Pins the behaviour of `RequestType.decoder`'s default date strategy
//  against the Supabase-emitted shapes we know about today:
//
//    * microsecond fractional precision  "2026-05-07T07:59:28.740599Z"
//    * millisecond fractional precision  "2026-05-07T07:59:28.740Z"
//    * no fractional component           "2026-05-07T07:59:28Z"
//
//  `ISO8601DateFormatter.withFractionalSeconds` is documented for
//  millisecond precision; the runtime is permissive about extra digits,
//  but we want a regression guard rather than relying on undocumented
//  behaviour.
//

import XCTest
@testable import Networking

final class JSONDecoderISO8601Tests: XCTestCase {
    private struct Wrapper: Decodable {
        let timestamp: Date
    }

    // MARK: - Microsecond precision (production backend format)

    func test_decode_microsecondFractional_decodesToCorrectInstant() throws {
        // Arrange
        let json = #"{"timestamp":"2026-05-07T07:59:28.740599Z"}"#.data(using: .utf8)!
        let decoder = makeDecoder()

        // Act
        let value = try decoder.decode(Wrapper.self, from: json)

        // Assert
        // Drop sub-second precision so the test doesn't depend on the SDK's
        // microsecond-vs-millisecond rounding. We only care that the wall-clock
        // second is correct.
        let components = Calendar(identifier: .gregorian).dateComponents(
            in: TimeZone(identifier: "UTC")!,
            from: value.timestamp
        )
        XCTAssertEqual(components.year, 2026)
        XCTAssertEqual(components.month, 5)
        XCTAssertEqual(components.day, 7)
        XCTAssertEqual(components.hour, 7)
        XCTAssertEqual(components.minute, 59)
        XCTAssertEqual(components.second, 28)
    }

    // MARK: - Millisecond precision (documented happy path)

    func test_decode_millisecondFractional_decodes() throws {
        // Arrange
        let json = #"{"timestamp":"2026-05-07T07:59:28.740Z"}"#.data(using: .utf8)!
        let decoder = makeDecoder()

        // Act / Assert
        XCTAssertNoThrow(try decoder.decode(Wrapper.self, from: json))
    }

    // MARK: - No fractional component (fallback path)

    func test_decode_noFractional_fallsBackAndDecodes() throws {
        // Arrange
        let json = #"{"timestamp":"2026-05-07T07:59:28Z"}"#.data(using: .utf8)!
        let decoder = makeDecoder()

        // Act / Assert
        XCTAssertNoThrow(try decoder.decode(Wrapper.self, from: json))
    }

    // MARK: - Malformed input

    func test_decode_garbageString_throwsDataCorrupted() {
        // Arrange
        let json = #"{"timestamp":"not-a-date"}"#.data(using: .utf8)!
        let decoder = makeDecoder()

        // Act / Assert
        XCTAssertThrowsError(try decoder.decode(Wrapper.self, from: json)) { error in
            guard case DecodingError.dataCorrupted = error else {
                XCTFail("Expected DecodingError.dataCorrupted, got \(error)")
                return
            }
        }
    }

    // MARK: - Helpers

    private func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601WithFractionalSeconds
        return decoder
    }
}
