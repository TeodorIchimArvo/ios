//
//  BackendCorePropertiesResponse.swift
//  Networking
//
//  Created by Farid Shabonov on 16.05.2026.
//

import Foundation

// MARK: - List item

/// Mirrors the live shape of `GET /properties` items on the Arvo backend-core
/// (Fly.dev). `id` is required so this type can safely conform to
/// `Identifiable` — items missing an `id` are dropped by the lenient list
/// decoder rather than collapsed into a single "nil" identity by SwiftUI's
/// `ForEach`. Every other field stays optional so partial /
/// forward-compatible responses don't abort the whole list decode.
public struct BackendCorePropertyListItem: Codable, Identifiable, Hashable {
    public let id: String
    public let title: String?
    public let longDescription: String?
    public let status: String?
    public let bedrooms: Int?
    public let bathrooms: Int?
    public let sizeSqFt: Double?
    public let sizeSqm: Double?
    public let purchasePrice: BackendCoreMoney?
    public let projectedAnnualGrossRentalAmount: BackendCoreMoney?
    public let projectedAnnualRentalReturnPct: Double?
    public let location: BackendCoreLocation?
    public let images: [BackendCoreImage]?
    public let funded: Double?
    public let investors: Int?
}

// MARK: - Nested value types

/// Money amount in `minorAmount` (smallest currency unit) plus the ISO
/// currency code. `displayAmount` converts to major units using the
/// currency's actual minor-unit divisor (most currencies = 100, JPY = 1,
/// BHD / KWD / OMR / JOD / TND = 1000). Defaults to /100 when the
/// currency is unknown — matches every currency the app ships today.
public struct BackendCoreMoney: Codable, Hashable {
    public let currency: String?
    public let minorAmount: Double?
    public let exchanged: ExchangedMoney?

    public var displayAmount: Double? {
        guard let minor = minorAmount else { return nil }
        return minor / Self.minorUnitDivisor(for: currency)
    }

    /// Smallest-unit divisor for the given ISO 4217 currency code.
    /// Three buckets cover every fiat currency Tap supports today:
    /// zero-decimal (JPY, KRW, VND), three-decimal (BHD, KWD, OMR, JOD,
    /// TND), and the standard two-decimal default for everything else
    /// (AED, USD, EUR, GBP, …).
    static func minorUnitDivisor(for currency: String?) -> Double {
        switch currency?.uppercased() {
        case "JPY", "KRW", "VND", "CLP", "PYG", "ISK":
            return 1
        case "BHD", "KWD", "OMR", "JOD", "TND":
            return 1000
        default:
            return 100
        }
    }

    public struct ExchangedMoney: Codable, Hashable {
        public let currency: String?
        public let minorAmount: Double?
    }
}

/// Property location object — `coords` + `city` + `area` reference.
public struct BackendCoreLocation: Codable, Hashable {
    public let city: String?
    public let coords: BackendCoreCoords?
    public let area: BackendCoreArea?
}

public struct BackendCoreCoords: Codable, Hashable {
    public let lat: Double?
    public let lng: Double?
}

public struct BackendCoreArea: Codable, Hashable {
    public let id: String?
    public let projectedAnnualValueGrowthPct: Double?
}

/// Image descriptor — either an object with `url`/`src` or a bare string.
/// Decoder accepts both so older payloads that ship plain URLs still work.
public struct BackendCoreImage: Codable, Hashable {
    public let url: String?

    public init(url: String?) {
        self.url = url
    }

    public init(from decoder: Decoder) throws {
        if let single = try? decoder.singleValueContainer(), let raw = try? single.decode(String.self) {
            self.url = raw
            return
        }
        let container = try decoder.container(keyedBy: ImageKeys.self)
        self.url = try container.decodeIfPresent(String.self, forKey: .url)
            ?? container.decodeIfPresent(String.self, forKey: .src)
            ?? container.decodeIfPresent(String.self, forKey: .href)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: ImageKeys.self)
        try container.encodeIfPresent(url, forKey: .url)
    }

    private enum ImageKeys: String, CodingKey {
        case url
        case src
        case href
    }
}

// MARK: - Detail-endpoint alias

/// `GET /properties/{id}` returns the same shape as a list item until proven
/// otherwise. Aliased so the call site reads as "details" even though the
/// underlying decode is shared.
public typealias BackendCorePropertyDetails = BackendCorePropertyListItem

// MARK: - List response wrapper

/// Response wrapper for `GET /properties`. Accepts a bare array OR an object
/// with one of: `data`, `items`, `properties`. Unknown wrappers decode to an
/// empty list rather than throwing so the caller never crashes on shape drift.
public struct BackendCorePropertiesListResponse: Decodable {
    public let items: [BackendCorePropertyListItem]

    public init(items: [BackendCorePropertyListItem]) {
        self.items = items
    }

    private enum WrapperKeys: String, CodingKey {
        case data
        case items
        case properties
    }

    public init(from decoder: Decoder) throws {
        if var unkeyed = try? decoder.unkeyedContainer() {
            self.items = Self.decodeLenient(from: &unkeyed)
            return
        }
        let container = try decoder.container(keyedBy: WrapperKeys.self)
        for key in [WrapperKeys.data, .items, .properties] {
            if var nested = try? container.nestedUnkeyedContainer(forKey: key) {
                self.items = Self.decodeLenient(from: &nested)
                return
            }
        }
        self.items = []
    }

    /// Decodes each element of `container` independently. Malformed elements
    /// are swallowed via the `AnyCodingValue` skip-helper instead of aborting
    /// the whole array. Symmetric leniency between the bare-array and keyed
    /// (data/items/properties) wrappers.
    private static func decodeLenient(from container: inout UnkeyedDecodingContainer) -> [BackendCorePropertyListItem] {
        var collected: [BackendCorePropertyListItem] = []
        while !container.isAtEnd {
            if let next = try? container.decode(BackendCorePropertyListItem.self) {
                collected.append(next)
                continue
            }
            _ = try? container.decode(AnyCodingValue.self)
        }
        return collected
    }
}

// MARK: - Internal skip-helper

/// `Decodable` that accepts any JSON value. Used by the lenient list decoder
/// to skip past elements that don't match the expected shape without aborting
/// the whole pass.
private struct AnyCodingValue: Decodable {
    // swiftlint:disable:next cyclomatic_complexity
    init(from decoder: Decoder) throws {
        if let container = try? decoder.singleValueContainer() {
            if (try? container.decode(Bool.self)) != nil { return }
            if (try? container.decode(Double.self)) != nil { return }
            if (try? container.decode(String.self)) != nil { return }
            if container.decodeNil() { return }
        }
        if var unkeyed = try? decoder.unkeyedContainer() {
            while !unkeyed.isAtEnd {
                _ = try? unkeyed.decode(Self.self)
            }
            return
        }
        if let keyed = try? decoder.container(keyedBy: AnyCodingKey.self) {
            for key in keyed.allKeys {
                _ = try? keyed.decode(Self.self, forKey: key)
            }
        }
    }
}

private struct AnyCodingKey: CodingKey {
    let stringValue: String
    let intValue: Int?
    init?(stringValue: String) {
        self.stringValue = stringValue
        self.intValue = nil
    }

    init?(intValue: Int) {
        self.stringValue = String(intValue)
        self.intValue = intValue
    }
}
