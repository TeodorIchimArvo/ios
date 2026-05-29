//
//  EdgeFunctionsServiceOrderAdapter.swift
//  Arvo
//
//  Production adapter bridging `EdgeFunctionsService` to `OrderDetailServicePort`.
//

import Foundation
import Networking

/// Adapts `EdgeFunctionsService` to `OrderDetailServicePort`. This is the
/// only type in the Investments feature that references the concrete service.
final class EdgeFunctionsServiceOrderAdapter: OrderDetailServicePort {
    private let service: EdgeFunctionsService

    init(service: EdgeFunctionsService) {
        self.service = service
    }

    func order(id: UUID) async throws -> OrderDetailedDto {
        try await service.getOrder(orderId: id)
    }

    func cancelInvestment(orderId: UUID, investmentId: UUID) async throws {
        try await service.cancelInvestment(orderId: orderId, investmentId: investmentId)
    }
}
