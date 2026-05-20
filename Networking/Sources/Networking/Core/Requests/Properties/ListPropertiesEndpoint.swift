//
//  ListPropertiesEndpoint.swift
//  Networking
//
//  Created by Farid Shabonov on 16.05.2026.
//

import Foundation

/// `GET /properties?page=&limit=&city=` — Arvo backend-core property listing.
///
/// `page` is 1-indexed, `limit` is page size, `city` is an optional case-sensitive
/// city filter. When `city` is nil or empty, the parameter is omitted.
public struct ListPropertiesEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/properties"
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user
    public let query: [URLQueryItem]

    public init(page: Int = 1, limit: Int = 100, city: String? = nil) {
        var items: [URLQueryItem] = [
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "limit", value: String(limit)),
        ]
        if let city, !city.isEmpty {
            items.append(URLQueryItem(name: "city", value: city))
        }
        self.query = items
    }
}
