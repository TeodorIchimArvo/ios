//
//  MoneyValueMapper.swift
//  RewardsInfrastructure
//
//  Bridges the `CommonDTO.MoneyValue` minor-unit wire DTO with the shared
//  `CommonDomain.Amount` value object. Both shapes now agree on minor units
//  so the conversion is a direct field-to-field copy — no per-currency
//  exponent or rounding required.
//

import CommonDTO
import CommonDomain
import Foundation

extension Amount {
    /// Build an `Amount` from a backend `MoneyValue`. Minor units and
    /// currency code are forwarded verbatim.
    public init(_ money: MoneyValue) {
        self.init(minorUnits: money.minorAmount, currency: money.currency)
    }
}

extension MoneyValue {
    /// Reverse of `Amount.init(_ money:)`. Useful for round-trip tests and
    /// for any future code that needs to push a domain `Amount` back over
    /// the wire.
    public init(_ amount: Amount) {
        self.init(minorAmount: amount.minorUnits, currency: amount.currency)
    }
}
