//
//  Wallet.swift
//  Networking
//
//  Created by Farid Shabonov on 15.01.2025.
//

import Foundation

/// Wallet model matching the new database schema
public struct Wallet: Codable, Identifiable {
    public let id: UUID
    public let userId: UUID
    public let currency: String
    public let createdAt: Date
    
    public enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case currency
        case createdAt = "created_at"
    }
}

/// Investment model
public struct Investment: Codable, Identifiable {
    public let id: UUID
    public let userId: UUID
    public let propertyId: UUID
    public let amountCents: Int64
    public let status: InvestmentStatus
    public let insertedAt: Date
    public let confirmedAt: Date?
    
    public enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case propertyId = "property_id"
        case amountCents = "amount_cents"
        case status
        case insertedAt = "inserted_at"
        case confirmedAt = "confirmed_at"
    }
}

/// Investment Status enum (custom type)
public enum InvestmentStatus: String, Codable, CaseIterable {
    case pending = "PENDING"
    case confirmed = "CONFIRMED"
    case cancelled = "CANCELLED"
    case failed = "FAILED"
}

/// Ledger Transaction model
public struct LedgerTransaction: Codable, Identifiable {
    public let id: UUID
    public let walletId: UUID?
    public let type: TransactionType
    public let status: TransactionStatus
    public let occurredAt: Date
    public let postedAt: Date?
    public let currency: String
    public let amountCents: Int64
    public let idempotencyKey: String
    public let metadata: [String: AnyCodable]
    public let pspEventId: String?
    public let pspPaymentId: String?
    public let amount: Int64?
    public let userId: UUID?
    
    public enum CodingKeys: String, CodingKey {
        case id
        case walletId = "wallet_id"
        case type
        case status
        case occurredAt = "occurred_at"
        case postedAt = "posted_at"
        case currency
        case amountCents = "amount_cents"
        case idempotencyKey = "idempotency_key"
        case metadata
        case pspEventId = "psp_event_id"
        case pspPaymentId = "psp_payment_id"
        case amount
        case userId = "user_id"
    }
}

/// Transaction Type enum (custom type)
public enum TransactionType: String, Codable, CaseIterable {
    case deposit = "DEPOSIT"
    case withdrawal = "WITHDRAWAL"
    case investment = "INVESTMENT"
    case dividend = "DIVIDEND"
    case fee = "FEE"
    case refund = "REFUND"
}

/// Transaction Status enum (custom type)
public enum TransactionStatus: String, Codable, CaseIterable {
    case pending = "pending"
    case completed = "completed"
    case failed = "failed"
    case cancelled = "cancelled"
}

/// Deposit Intent model
public struct DepositIntent: Codable, Identifiable {
    public let id: UUID
    public let walletId: UUID
    public let userId: UUID
    public let method: DepositMethod
    public let amountCents: Int64
    public let currency: String
    public let provider: String?
    public let providerPaymentId: String?
    public let status: DepositStatus
    public let clientSecret: String?
    public let idempotencyKey: String
    public let metadata: [String: AnyCodable]
    public let createdAt: Date
    public let updatedAt: Date
    
    public enum CodingKeys: String, CodingKey {
        case id
        case walletId = "wallet_id"
        case userId = "user_id"
        case method
        case amountCents = "amount_cents"
        case currency
        case provider
        case providerPaymentId = "provider_payment_id"
        case status
        case clientSecret = "client_secret"
        case idempotencyKey = "idempotency_key"
        case metadata
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

/// Deposit Method enum (custom type)
public enum DepositMethod: String, Codable, CaseIterable {
    case card = "CARD"
    case bank = "BANK"
    case applePay = "APPLE_PAY"
    case googlePay = "GOOGLE_PAY"
}

/// Deposit Status enum (custom type)
public enum DepositStatus: String, Codable, CaseIterable {
    case created = "created"
    case processing = "processing"
    case completed = "completed"
    case failed = "failed"
    case cancelled = "cancelled"
}

/// Withdrawal Request model
public struct WithdrawalRequest: Codable, Identifiable {
    public let id: UUID
    public let walletId: UUID
    public let userId: UUID
    public let method: WithdrawalMethod
    public let methodId: UUID
    public let amountCents: Int64
    public let currency: String
    public let status: WithdrawalStatus
    public let delayUntil: Date?
    public let failureReason: String?
    public let idempotencyKey: String
    public let metadata: [String: AnyCodable]
    public let createdAt: Date
    public let updatedAt: Date
    public let payoutMethodId: UUID?
    
    public enum CodingKeys: String, CodingKey {
        case id
        case walletId = "wallet_id"
        case userId = "user_id"
        case method
        case methodId = "method_id"
        case amountCents = "amount_cents"
        case currency
        case status
        case delayUntil = "delay_until"
        case failureReason = "failure_reason"
        case idempotencyKey = "idempotency_key"
        case metadata
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case payoutMethodId = "payout_method_id"
    }
}

/// Withdrawal Method enum (custom type)
public enum WithdrawalMethod: String, Codable, CaseIterable {
    case bank = "BANK"
    case card = "CARD"
    case wire = "WIRE"
}

/// Withdrawal Status enum (custom type)
public enum WithdrawalStatus: String, Codable, CaseIterable {
    case requested = "requested"
    case processing = "processing"
    case completed = "completed"
    case failed = "failed"
    case cancelled = "cancelled"
}

/// Helper for handling AnyCodable in JSON
public struct AnyCodable: Codable {
    public let value: Any
    
    public init(_ value: Any) {
        self.value = value
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        if let string = try? container.decode(String.self) {
            value = string
        } else if let int = try? container.decode(Int.self) {
            value = int
        } else if let double = try? container.decode(Double.self) {
            value = double
        } else if let bool = try? container.decode(Bool.self) {
            value = bool
        } else if let array = try? container.decode([AnyCodable].self) {
            value = array.map { $0.value }
        } else if let dictionary = try? container.decode([String: AnyCodable].self) {
            value = dictionary.mapValues { $0.value }
        } else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "AnyCodable value cannot be decoded")
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        
        if let string = value as? String {
            try container.encode(string)
        } else if let int = value as? Int {
            try container.encode(int)
        } else if let double = value as? Double {
            try container.encode(double)
        } else if let bool = value as? Bool {
            try container.encode(bool)
        } else if let array = value as? [Any] {
            try container.encode(array.map { AnyCodable($0) })
        } else if let dictionary = value as? [String: Any] {
            try container.encode(dictionary.mapValues { AnyCodable($0) })
        } else {
            throw EncodingError.invalidValue(value, EncodingError.Context(codingPath: container.codingPath, debugDescription: "AnyCodable value cannot be encoded"))
        }
    }
}

/// Dictionary model for lookup table types
public struct Dictionary: Codable, Identifiable {
    public let id: UUID
    public let name: String
    public let description: String?
    public let createdAt: Date?
    public let updatedAt: Date?
    
    public enum CodingKeys: String, CodingKey {
        case id
        case name
        case description
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    public init(id: UUID, name: String, description: String? = nil, createdAt: Date? = nil, updatedAt: Date? = nil) {
        self.id = id
        self.name = name
        self.description = description
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

/// Dictionary Value model for lookup tables
public struct DictionaryValue: Codable, Identifiable {
    public let id: UUID
    public let dictionaryId: UUID?
    public let value: String
    public let isDeleted: Bool
    public let sortOrder: Int64?
    public let createdAt: Date?
    
    public enum CodingKeys: String, CodingKey {
        case id
        case dictionaryId = "dictionary_id"
        case value
        case isDeleted = "is_deleted"
        case sortOrder = "sort_order"
        case createdAt = "created_at"
    }
    
    public init(id: UUID, dictionaryId: UUID?, value: String, isDeleted: Bool = false, sortOrder: Int64? = nil, createdAt: Date? = nil) {
        self.id = id
        self.dictionaryId = dictionaryId
        self.value = value
        self.isDeleted = isDeleted
        self.sortOrder = sortOrder
        self.createdAt = createdAt
    }
}
