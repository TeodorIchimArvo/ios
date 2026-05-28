//
//  SavedBank.swift
//  Networking
//
//  Models for the backend-core saved-banks endpoints
//  (`GET /api/v1/saved-banks/validation-config`,
//  `GET/POST /api/v1/saved-banks`,
//  `DELETE /api/v1/saved-banks/{savedBankId}`).
//

import Foundation

// MARK: - Enums

/// Mirrors `SavedBankState`.
public enum SavedBankState: String, Codable, Hashable {
    case created = "CREATED"
    case approved = "APPROVED"
    case denied = "DENIED"
    case deleted = "DELETED"
}

/// Mirrors `AccountIdentifierType`.
public enum AccountIdentifierType: String, Codable, Hashable {
    case iban = "IBAN"
    case accountNumber = "ACCOUNT_NUMBER"
}

// MARK: - Resource DTO

/// Mirrors `SavedBankDto`.
///
/// `maskedAccountIdentifier` is the only account-identifier projection the
/// public API returns — the full IBAN / account number stays server-side.
public struct SavedBankDto: Codable, Hashable {
    public let id: UUID
    public let state: SavedBankState
    public let countryCode: String
    public let currency: String
    public let bankName: String
    public let branchName: String?
    public let accountIdentifierType: AccountIdentifierType
    public let maskedAccountIdentifier: String
    public let swift: String
    public let createdAt: Date

    public init(
        id: UUID,
        state: SavedBankState,
        countryCode: String,
        currency: String,
        bankName: String,
        branchName: String?,
        accountIdentifierType: AccountIdentifierType,
        maskedAccountIdentifier: String,
        swift: String,
        createdAt: Date
    ) {
        self.id = id
        self.state = state
        self.countryCode = countryCode
        self.currency = currency
        self.bankName = bankName
        self.branchName = branchName
        self.accountIdentifierType = accountIdentifierType
        self.maskedAccountIdentifier = maskedAccountIdentifier
        self.swift = swift
        self.createdAt = createdAt
    }
}

// MARK: - Create request

/// Request body for `POST /api/v1/saved-banks`.
public struct CreateSavedBankRequest: Codable, Hashable {
    public let countryCode: String
    public let currency: String
    public let bankName: String
    public let branchName: String?
    public let swift: String
    public let accountIdentifierType: AccountIdentifierType
    public let accountIdentifier: String

    public init(
        countryCode: String,
        currency: String,
        bankName: String,
        branchName: String?,
        swift: String,
        accountIdentifierType: AccountIdentifierType,
        accountIdentifier: String
    ) {
        self.countryCode = countryCode
        self.currency = currency
        self.bankName = bankName
        self.branchName = branchName
        self.swift = swift
        self.accountIdentifierType = accountIdentifierType
        self.accountIdentifier = accountIdentifier
    }
}

// MARK: - Validation config

/// One entry of the response of `GET /api/v1/saved-banks/validation-config`.
public struct SavedBankValidationConfigItem: Codable, Hashable {
    public let countryCode: String
    public let supported: Bool
    public let requiredFields: [SavedBankValidationField]

    public init(countryCode: String, supported: Bool, requiredFields: [SavedBankValidationField]) {
        self.countryCode = countryCode
        self.supported = supported
        self.requiredFields = requiredFields
    }
}

/// A single field rule inside `SavedBankValidationConfigItem.requiredFields`.
///
/// The backend's `validation` object is intentionally open-ended
/// (`additionalProperties: true`) so the client can keep checks aligned with
/// the server without coupling to a fixed schema. We decode it into a small
/// `JSONValue` map so callers can pattern-match common shapes
/// (`allowedValues`, `regex`, `checksumAlgorithm`) without losing fidelity.
public struct SavedBankValidationField: Codable, Hashable {
    public let key: String
    public let validation: [String: JSONValue]

    public init(key: String, validation: [String: JSONValue]) {
        self.key = key
        self.validation = validation
    }
}

/// Type-safe representation of an arbitrary JSON value. Used for the
/// open-ended `validation` payload on `SavedBankValidationField`. Lives next
/// to its only consumer until a second open-payload field appears.
public enum JSONValue: Codable, Hashable {
    case null
    case bool(Bool)
    case int(Int64)
    case double(Double)
    case string(String)
    case array([JSONValue])
    case object([String: JSONValue])

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
            return
        }
        if let value = try? container.decode(Bool.self) {
            self = .bool(value)
            return
        }
        if let value = try? container.decode(Int64.self) {
            self = .int(value)
            return
        }
        if let value = try? container.decode(Double.self) {
            self = .double(value)
            return
        }
        if let value = try? container.decode(String.self) {
            self = .string(value)
            return
        }
        if let value = try? container.decode([JSONValue].self) {
            self = .array(value)
            return
        }
        if let value = try? container.decode([String: JSONValue].self) {
            self = .object(value)
            return
        }
        throw DecodingError.dataCorruptedError(
            in: container,
            debugDescription: "Unsupported JSON value"
        )
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .null: try container.encodeNil()
        case .bool(let value): try container.encode(value)
        case .int(let value): try container.encode(value)
        case .double(let value): try container.encode(value)
        case .string(let value): try container.encode(value)
        case .array(let value): try container.encode(value)
        case .object(let value): try container.encode(value)
        }
    }
}
