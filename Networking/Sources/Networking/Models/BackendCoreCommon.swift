//
//  BackendCoreCommon.swift
//  Networking
//
//  Shared DTOs and enums for the Arvo backend-core API
//  (https://arvo-backend-core-dev.fly.dev). Field names mirror the OpenAPI
//  spec at `/openapi/arvo-public-api.yaml` exactly (camelCase, no
//  CodingKeys remap).
//

import Foundation

// MARK: - Money

/// Mirrors `MoneyValue` from the spec: amount in minor units (cents) plus ISO currency code.
public struct MoneyValue: Codable, Hashable {
    public let minorAmount: Int64
    public let currency: String

    public init(minorAmount: Int64, currency: String) {
        self.minorAmount = minorAmount
        self.currency = currency
    }
}

/// Mirrors `ExchangedMoneyValue` — base amount in property currency plus an
/// `exchanged` value in the user's display currency.
public struct ExchangedMoneyValue: Codable, Hashable {
    public let minorAmount: Int64
    public let currency: String
    public let exchanged: MoneyValue

    public init(minorAmount: Int64, currency: String, exchanged: MoneyValue) {
        self.minorAmount = minorAmount
        self.currency = currency
        self.exchanged = exchanged
    }
}

/// Spec models PositiveAedMoneyValue / PositiveWholeAedMoneyValue as
/// constrained MoneyValue subtypes. iOS uses the same shape and relies on
/// the backend to validate the constraints (currency=AED, divisible by 100).
public typealias PositiveAedMoneyValue = MoneyValue
public typealias PositiveWholeAedMoneyValue = MoneyValue

// MARK: - Payment sources (discriminated unions)

/// Mirrors `DepositPaymentSource` (CARD, SAVED_CARD, APPLE_PAY, GOOGLE_PAY, WIRE).
public enum DepositPaymentSource: Codable, Hashable {
    case card(tokenId: String, saveCard: Bool)
    case savedCard(cardId: UUID)
    case applePay(tokenData: String)
    case googlePay(tokenData: String)
    case wire

    private enum CodingKeys: String, CodingKey {
        case method, tokenId, saveCard, cardId, tokenData
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let method = try container.decode(String.self, forKey: .method)
        switch method {
        case "CARD":
            let tokenId = try container.decode(String.self, forKey: .tokenId)
            let saveCard = try container.decodeIfPresent(Bool.self, forKey: .saveCard) ?? false
            self = .card(tokenId: tokenId, saveCard: saveCard)
        case "SAVED_CARD":
            self = .savedCard(cardId: try container.decode(UUID.self, forKey: .cardId))
        case "APPLE_PAY":
            self = .applePay(tokenData: try container.decode(String.self, forKey: .tokenData))
        case "GOOGLE_PAY":
            self = .googlePay(tokenData: try container.decode(String.self, forKey: .tokenData))
        case "WIRE":
            self = .wire
        default:
            throw DecodingError.dataCorruptedError(forKey: .method, in: container, debugDescription: "Unknown deposit payment method: \(method)")
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .card(let tokenId, let saveCard):
            try container.encode("CARD", forKey: .method)
            try container.encode(tokenId, forKey: .tokenId)
            try container.encode(saveCard, forKey: .saveCard)
        case .savedCard(let cardId):
            try container.encode("SAVED_CARD", forKey: .method)
            try container.encode(cardId, forKey: .cardId)
        case .applePay(let tokenData):
            try container.encode("APPLE_PAY", forKey: .method)
            try container.encode(tokenData, forKey: .tokenData)
        case .googlePay(let tokenData):
            try container.encode("GOOGLE_PAY", forKey: .method)
            try container.encode(tokenData, forKey: .tokenData)
        case .wire:
            try container.encode("WIRE", forKey: .method)
        }
    }
}

/// Mirrors `CheckoutPaymentSource` (deposit sources plus WALLET).
public enum CheckoutPaymentSource: Codable, Hashable {
    case card(tokenId: String, saveCard: Bool)
    case savedCard(cardId: UUID)
    case applePay(tokenData: String)
    case googlePay(tokenData: String)
    case wire
    case wallet

    private enum CodingKeys: String, CodingKey {
        case method, tokenId, saveCard, cardId, tokenData
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let method = try container.decode(String.self, forKey: .method)
        switch method {
        case "CARD":
            let tokenId = try container.decode(String.self, forKey: .tokenId)
            let saveCard = try container.decodeIfPresent(Bool.self, forKey: .saveCard) ?? false
            self = .card(tokenId: tokenId, saveCard: saveCard)
        case "SAVED_CARD":
            self = .savedCard(cardId: try container.decode(UUID.self, forKey: .cardId))
        case "APPLE_PAY":
            self = .applePay(tokenData: try container.decode(String.self, forKey: .tokenData))
        case "GOOGLE_PAY":
            self = .googlePay(tokenData: try container.decode(String.self, forKey: .tokenData))
        case "WIRE":
            self = .wire
        case "WALLET":
            self = .wallet
        default:
            throw DecodingError.dataCorruptedError(forKey: .method, in: container, debugDescription: "Unknown checkout payment method: \(method)")
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .card(let tokenId, let saveCard):
            try container.encode("CARD", forKey: .method)
            try container.encode(tokenId, forKey: .tokenId)
            try container.encode(saveCard, forKey: .saveCard)
        case .savedCard(let cardId):
            try container.encode("SAVED_CARD", forKey: .method)
            try container.encode(cardId, forKey: .cardId)
        case .applePay(let tokenData):
            try container.encode("APPLE_PAY", forKey: .method)
            try container.encode(tokenData, forKey: .tokenData)
        case .googlePay(let tokenData):
            try container.encode("GOOGLE_PAY", forKey: .method)
            try container.encode(tokenData, forKey: .tokenData)
        case .wire:
            try container.encode("WIRE", forKey: .method)
        case .wallet:
            try container.encode("WALLET", forKey: .method)
        }
    }
}

// MARK: - PSP / Wire instructions

/// Mirrors `PspInstructionsDto`. `redirectUrl` is non-nil when 3DS is required.
public struct PspInstructionsDto: Codable, Hashable {
    public let resourceId: UUID
    public let redirectUrl: String?

    public init(resourceId: UUID, redirectUrl: String?) {
        self.resourceId = resourceId
        self.redirectUrl = redirectUrl
    }
}

/// Mirrors `WireInstructionsDto`.
public struct WireInstructionsDto: Codable, Hashable {
    public let bankName: String
    public let swiftBic: String
    public let beneficiaryName: String
    public let iban: String
    public let virtualAccountEncryptedNumber: String
    public let amount: PositiveAedMoneyValue
    public let reference: String?

    public init(
        bankName: String,
        swiftBic: String,
        beneficiaryName: String,
        iban: String,
        virtualAccountEncryptedNumber: String,
        amount: PositiveAedMoneyValue,
        reference: String?
    ) {
        self.bankName = bankName
        self.swiftBic = swiftBic
        self.beneficiaryName = beneficiaryName
        self.iban = iban
        self.virtualAccountEncryptedNumber = virtualAccountEncryptedNumber
        self.amount = amount
        self.reference = reference
    }
}

// MARK: - State enums (lifecycle)

public enum BackendOrderState: String, Codable, Hashable {
    case pending = "PENDING"
    case completed = "COMPLETED"
    case cancelled = "CANCELLED"
}

public enum BackendPaymentState: String, Codable, Hashable {
    case pending = "PENDING"
    case completed = "COMPLETED"
    case cancelled = "CANCELLED"
    case expired = "EXPIRED"
    case failed = "FAILED"
}

public enum BackendPaymentMethod: String, Codable, Hashable {
    case rewards = "REWARDS"
    case wallet = "WALLET"
    case wire = "WIRE"
    case card = "CARD"
    case savedCard = "SAVED_CARD"
    case applePay = "APPLE_PAY"
    case googlePay = "GOOGLE_PAY"
}

public enum BackendInvestmentState: String, Codable, Hashable {
    case pending = "PENDING"
    case completed = "COMPLETED"
    case cancelled = "CANCELLED"
}

public enum InvestmentEligibilityViolationCode: String, Codable, Hashable {
    case kycNotEligible = "KYC_NOT_ELIGIBLE"
    case fundingNotInvestable = "FUNDING_NOT_INVESTABLE"
    case amountNotWhole = "AMOUNT_NOT_WHOLE"
    case amountBelowMinimum = "AMOUNT_BELOW_MINIMUM"
    case amountAboveMaximum = "AMOUNT_ABOVE_MAXIMUM"
}

public enum TapDepositState: String, Codable, Hashable {
    case created = "CREATED"
    case initiated = "INITIATED"
    case captured = "CAPTURED"
    case completed = "COMPLETED"
    case failed = "FAILED"
}

public enum TapDepositMethod: String, Codable, Hashable {
    case card = "CARD"
    case savedCard = "SAVED_CARD"
    case applePay = "APPLE_PAY"
    case googlePay = "GOOGLE_PAY"
    case wire = "WIRE"
}

public enum TapSavedCardState: String, Codable, Hashable {
    case pending = "PENDING"
    case active = "ACTIVE"
    case failed = "FAILED"
    case deleted = "DELETED"
}

public enum BackendPropertyFundingState: String, Codable, Hashable {
    case created = "CREATED"
    case archived = "ARCHIVED"
    case active = "ACTIVE"
    case funded = "FUNDED"
    case notFunded = "NOT_FUNDED"
    case finalised = "FINALISED"
}

public enum BackendPropertyInvestmentStrategy: String, Codable, Hashable {
    case balanced = "BALANCED"
    case highGrowth = "HIGH_GROWTH"
    case highYield = "HIGH_YIELD"
    case fixAndFlip = "FIX_AND_FLIP"
}

/// Wraps the spec's bare-string `PropertyInvestmentStrategyDto { name }`.
public struct PropertyInvestmentStrategyDto: Codable, Hashable {
    public let name: BackendPropertyInvestmentStrategy

    public init(name: BackendPropertyInvestmentStrategy) {
        self.name = name
    }
}
