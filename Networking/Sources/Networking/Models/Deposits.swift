//
//  Deposits.swift
//  Networking
//
//  Models for the backend-core deposit endpoints
//  (`POST /api/v1/deposits`, `GET /api/v1/deposits/tap`).
//

import Foundation

/// Request body for `POST /api/v1/deposits`.
public struct CreateDepositRequest: Codable, Hashable {
    public let idempotencyKey: String
    public let amount: PositiveAedMoneyValue
    public let source: DepositPaymentSource

    public init(idempotencyKey: String, amount: PositiveAedMoneyValue, source: DepositPaymentSource) {
        self.idempotencyKey = idempotencyKey
        self.amount = amount
        self.source = source
    }
}

/// Mirrors `CreateDepositResponse` (oneOf PSP / Wire).
/// The variant is determined by which key is present in the JSON body.
public enum CreateDepositResponse: Codable, Hashable {
    case psp(PspInstructionsDto)
    case wire(WireInstructionsDto)

    private enum CodingKeys: String, CodingKey {
        case pspInstructions, wireInstructions
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let psp = try container.decodeIfPresent(PspInstructionsDto.self, forKey: .pspInstructions) {
            self = .psp(psp)
            return
        }
        if let wire = try container.decodeIfPresent(WireInstructionsDto.self, forKey: .wireInstructions) {
            self = .wire(wire)
            return
        }
        throw DecodingError.dataCorrupted(
            DecodingError.Context(
                codingPath: decoder.codingPath,
                debugDescription: "CreateDepositResponse missing both pspInstructions and wireInstructions"
            )
        )
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .psp(let psp):
            try container.encode(psp, forKey: .pspInstructions)
        case .wire(let wire):
            try container.encode(wire, forKey: .wireInstructions)
        }
    }
}

/// Mirrors `TapDepositDto`.
public struct TapDepositDto: Codable, Hashable {
    public let id: UUID
    public let createdAt: Date
    public let updatedAt: Date
    public let state: TapDepositState
    public let method: TapDepositMethod
    public let amount: MoneyValue
    public let settledAmount: MoneyValue?
    public let transactionId: UUID?

    public init(
        id: UUID,
        createdAt: Date,
        updatedAt: Date,
        state: TapDepositState,
        method: TapDepositMethod,
        amount: MoneyValue,
        settledAmount: MoneyValue?,
        transactionId: UUID?
    ) {
        self.id = id
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.state = state
        self.method = method
        self.amount = amount
        self.settledAmount = settledAmount
        self.transactionId = transactionId
    }
}
