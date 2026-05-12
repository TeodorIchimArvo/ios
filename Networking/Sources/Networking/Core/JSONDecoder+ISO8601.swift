//
//  JSONDecoder+ISO8601.swift
//  Networking
//
//  Custom date-decoding strategy that accepts ISO 8601 with or without
//  fractional seconds. The backend emits microsecond precision (e.g.
//  "2026-05-07T07:59:28.740599Z") which `ISO8601DateFormatter`'s default
//  options reject — this strategy tries fractional first and falls back to
//  non-fractional so older / future fixtures both decode.
//

import Foundation

public extension JSONDecoder.DateDecodingStrategy {
    static let iso8601WithFractionalSeconds: JSONDecoder.DateDecodingStrategy = .custom { decoder in
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)
        if let date = Self.fractionalFormatter.date(from: raw) {
            return date
        }
        if let date = Self.plainFormatter.date(from: raw) {
            return date
        }
        throw DecodingError.dataCorruptedError(
            in: container,
            debugDescription: "Cannot decode ISO 8601 date string: \(raw)"
        )
    }

    private static let fractionalFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static let plainFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()
}
