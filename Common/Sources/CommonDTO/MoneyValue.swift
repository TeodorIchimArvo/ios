import Foundation

// MARK: - Money

/// Mirrors `MoneyValue` from the OpenAPI spec: amount in minor units (e.g.
/// AED fils, USD cents) plus ISO currency code. Lives in `CommonDTO` so the
/// Networking package and every feature *Infrastructure* target share one
/// definition — mappers can then convert in one line:
///
/// ```swift
/// import CommonDomain   // Amount
/// import CommonDTO      // MoneyValue
///
/// extension Amount {
///     init(_ money: MoneyValue) {
///         self.init(minorUnits: money.minorAmount, currency: money.currency)
///     }
/// }
/// ```
public struct MoneyValue: Codable, Hashable, Sendable {
    public let minorAmount: Int64
    public let currency: String

    public init(minorAmount: Int64, currency: String) {
        self.minorAmount = minorAmount
        self.currency = currency
    }
}

/// Mirrors `ExchangedMoneyValue` — base amount in property currency plus
/// an `exchanged` value in the user's display currency.
public struct ExchangedMoneyValue: Codable, Hashable, Sendable {
    public let minorAmount: Int64
    public let currency: String
    public let exchanged: MoneyValue

    public init(minorAmount: Int64, currency: String, exchanged: MoneyValue) {
        self.minorAmount = minorAmount
        self.currency = currency
        self.exchanged = exchanged
    }
}

/// The OpenAPI spec models `PositiveAedMoneyValue` and
/// `PositiveWholeAedMoneyValue` as constrained `MoneyValue` subtypes. iOS
/// uses the same shape and relies on the backend to validate the
/// constraints (currency=AED, divisible by 100).
public typealias PositiveAedMoneyValue = MoneyValue
public typealias PositiveWholeAedMoneyValue = MoneyValue
