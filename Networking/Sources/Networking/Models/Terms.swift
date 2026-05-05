//
//  Terms.swift
//  Networking
//
//  Models for the backend-core Terms & Conditions endpoints
//  (`GET /terms/current`, `POST /terms/accept`).
//

import Foundation

/// Mirrors `TermsResponse` from the spec.
public struct TermsResponse: Codable, Hashable {
    public let id: UUID
    public let version: Int
    public let contentUrl: String
    public let publishedAt: Date

    public init(id: UUID, version: Int, contentUrl: String, publishedAt: Date) {
        self.id = id
        self.version = version
        self.contentUrl = contentUrl
        self.publishedAt = publishedAt
    }
}

/// Mirrors `AcceptTermsResponse` from the spec.
public struct AcceptTermsResponse: Codable, Hashable {
    public let acceptedAt: Date

    public init(acceptedAt: Date) {
        self.acceptedAt = acceptedAt
    }
}
