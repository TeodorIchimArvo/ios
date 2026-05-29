//
//  OrderDetailServicePort.swift
//  Arvo
//
//  The port the order/investment detail view model depends on. Keeps the
//  view model free of any concrete service reference.
//

import Foundation
import Networking

/// Minimal port that the view model requires. The only conformer in
/// production is `EdgeFunctionsServiceOrderAdapter`. Tests can substitute
/// any mock that satisfies the protocol.
protocol OrderDetailServicePort {
    /// Fetches the detailed order including investments and optional payment.
    func order(id: UUID) async throws -> OrderDetailedDto
    /// Cancels one investment inside the order (48-hour window).
    func cancelInvestment(orderId: UUID, investmentId: UUID) async throws
    /// Bank details for the Wire Transfer Details section. `getOrder` does not
    /// return these, so production yields `nil` (section hidden) until a
    /// checkout response or future endpoint supplies them.
    var wireDetails: WireDetailsPresentation? { get }
}

extension OrderDetailServicePort {
    /// Default: no wire details. Conformers that have them (e.g. previews)
    /// override this.
    var wireDetails: WireDetailsPresentation? { nil }
}
