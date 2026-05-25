import CommonDomain
import Foundation

public enum OrderState: Hashable, Sendable {
    case pending
    case completed
    case cancelled
}

public struct OrderInvestment: Hashable, Sendable, Identifiable {
    public let id: UUID
    public let propertyId: UUID
    public let propertyTitle: String
    public let amount: Amount
    public let shares: Int?

    public init(
        id: UUID,
        propertyId: UUID,
        propertyTitle: String,
        amount: Amount,
        shares: Int?
    ) {
        self.id = id
        self.propertyId = propertyId
        self.propertyTitle = propertyTitle
        self.amount = amount
        self.shares = shares
    }
}

/// Domain projection of an order returned by `POST /orders` / `GET /orders/{id}`.
/// `originalAmount` is the pre-rewards total; `amount` is what the user will
/// actually pay after server-side rewards application. `expiresAt` drives the
/// reservation countdown shown in the checkout sheet.
public struct Order: Hashable, Sendable, Identifiable {
    public let id: UUID
    public let state: OrderState
    public let originalAmount: Amount
    public let amount: Amount
    public let expiresAt: Date?
    public let investments: [OrderInvestment]

    public init(
        id: UUID,
        state: OrderState,
        originalAmount: Amount,
        amount: Amount,
        expiresAt: Date?,
        investments: [OrderInvestment]
    ) {
        self.id = id
        self.state = state
        self.originalAmount = originalAmount
        self.amount = amount
        self.expiresAt = expiresAt
        self.investments = investments
    }
}
