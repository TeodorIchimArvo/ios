//
//  SavedCard.swift
//  Networking
//
//  Models for the backend-core saved-cards endpoints
//  (`GET/POST /api/v1/saved-cards`, `GET /api/v1/saved-cards/by`,
//  `DELETE /api/v1/saved-cards/{id}`).
//

import Foundation

/// Request body for `POST /api/v1/saved-cards`.
public struct SaveCardRequest: Codable, Hashable {
    public let tokenId: String

    public init(tokenId: String) {
        self.tokenId = tokenId
    }
}

/// Mirrors `TapSavedCardDto` from the spec.
///
/// `chargeId` is the Tap charge reference produced during verification and is
/// only present until the verification settles; once `state == .active` the
/// card is identified by `cardId`. All other fields are required per spec.
public struct TapSavedCardDto: Codable, Hashable {
    public let id: UUID
    public let state: TapSavedCardState
    public let chargeId: String?
    public let cardId: String
    public let brand: String
    public let lastFour: String
    public let expMonth: Int
    public let expYear: Int
    public let createdAt: Date

    public init(
        id: UUID,
        state: TapSavedCardState,
        chargeId: String?,
        cardId: String,
        brand: String,
        lastFour: String,
        expMonth: Int,
        expYear: Int,
        createdAt: Date
    ) {
        self.id = id
        self.state = state
        self.chargeId = chargeId
        self.cardId = cardId
        self.brand = brand
        self.lastFour = lastFour
        self.expMonth = expMonth
        self.expYear = expYear
        self.createdAt = createdAt
    }
}
