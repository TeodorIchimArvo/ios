//
//  CancelInvestmentEndpoint.swift
//  Networking
//

import Foundation

/// `DELETE /api/v1/orders/{orderId}/investments/{investmentId}` — cancel one
/// completed investment in an order. 204 on success; idempotent; 409 if the
/// cancellation window is closed.
public struct CancelInvestmentEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path: String
    public let method: HTTPMethod = .delete
    public let authentication: AuthStrategy = .user

    public init(orderId: UUID, investmentId: UUID) {
        self.path = "/api/v1/orders/\(orderId.uuidString)/investments/\(investmentId.uuidString)"
    }
}
