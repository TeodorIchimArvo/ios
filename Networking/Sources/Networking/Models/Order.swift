//
//  Order.swift
//  Networking
//
//  Models for the backend-core orders + checkout endpoints
//  (`GET/POST /api/v1/orders`, `GET/DELETE /api/v1/orders/{id}`,
//  `POST /api/v1/orders/{id}/checkout`).
//

import CommonDTO
import Foundation

/// Request body for `POST /api/v1/orders`.
public struct CreateOrderRequest: Codable, Hashable {
    public let idempotencyKey: String

    public init(idempotencyKey: String) {
        self.idempotencyKey = idempotencyKey
    }
}

/// Request body for `POST /api/v1/orders/{orderId}/checkout`.
public struct CreateCheckoutRequest: Codable, Hashable {
    public let applyRewards: Bool
    public let source: CheckoutPaymentSource

    public init(applyRewards: Bool = false, source: CheckoutPaymentSource) {
        self.applyRewards = applyRewards
        self.source = source
    }
}

/// Mirrors `PaymentDto` — payment record attached to an order.
public struct PaymentDto: Codable, Hashable {
    public let id: UUID
    public let createdAt: Date
    public let updatedAt: Date
    public let state: BackendPaymentState
    public let orderId: UUID
    public let method: BackendPaymentMethod
    public let amount: MoneyValue
    public let settledAmount: MoneyValue?
    public let rewardsInvestedAmount: MoneyValue?
    public let totalInvestedAmount: MoneyValue?
    public let pspReference: String?
    public let wireReference: String?
    public let finishedAt: Date?

    public init(
        id: UUID,
        createdAt: Date,
        updatedAt: Date,
        state: BackendPaymentState,
        orderId: UUID,
        method: BackendPaymentMethod,
        amount: MoneyValue,
        settledAmount: MoneyValue?,
        rewardsInvestedAmount: MoneyValue?,
        totalInvestedAmount: MoneyValue?,
        pspReference: String?,
        wireReference: String?,
        finishedAt: Date?
    ) {
        self.id = id
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.state = state
        self.orderId = orderId
        self.method = method
        self.amount = amount
        self.settledAmount = settledAmount
        self.rewardsInvestedAmount = rewardsInvestedAmount
        self.totalInvestedAmount = totalInvestedAmount
        self.pspReference = pspReference
        self.wireReference = wireReference
        self.finishedAt = finishedAt
    }
}

/// Mirrors `InvestmentDetailedDto` — investment line within an order.
public struct InvestmentDetailedDto: Codable, Hashable {
    public let id: UUID
    public let state: BackendInvestmentState
    public let amount: MoneyValue
    public let rewardsInvestedAmount: MoneyValue?
    public let totalInvestedAmount: MoneyValue?
    public let investedShares: Int?
    public let property: InvestmentPropertySummaryDto

    public init(
        id: UUID,
        state: BackendInvestmentState,
        amount: MoneyValue,
        rewardsInvestedAmount: MoneyValue?,
        totalInvestedAmount: MoneyValue?,
        investedShares: Int?,
        property: InvestmentPropertySummaryDto
    ) {
        self.id = id
        self.state = state
        self.amount = amount
        self.rewardsInvestedAmount = rewardsInvestedAmount
        self.totalInvestedAmount = totalInvestedAmount
        self.investedShares = investedShares
        self.property = property
    }
}

/// Mirrors `OrderDetailedDto` — what list/get endpoints return.
public struct OrderDetailedDto: Codable, Hashable {
    public let id: UUID
    public let createdAt: Date
    public let updatedAt: Date
    public let state: BackendOrderState
    public let userId: UUID
    public let idempotencyKey: String
    public let originalAmount: MoneyValue
    public let amount: MoneyValue
    public let expiresAt: Date?
    public let finishedAt: Date?
    public let payment: PaymentDto?
    public let investments: [InvestmentDetailedDto]

    public init(
        id: UUID,
        createdAt: Date,
        updatedAt: Date,
        state: BackendOrderState,
        userId: UUID,
        idempotencyKey: String,
        originalAmount: MoneyValue,
        amount: MoneyValue,
        expiresAt: Date?,
        finishedAt: Date?,
        payment: PaymentDto?,
        investments: [InvestmentDetailedDto]
    ) {
        self.id = id
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.state = state
        self.userId = userId
        self.idempotencyKey = idempotencyKey
        self.originalAmount = originalAmount
        self.amount = amount
        self.expiresAt = expiresAt
        self.finishedAt = finishedAt
        self.payment = payment
        self.investments = investments
    }
}

/// Mirrors `CreateCheckoutResponse` — order with optional PSP / wire instructions.
/// Response-only DTO: `WireInstructionsDto` is `Decodable`, so this stays
/// `Decodable` too (Encodable synthesis would fail).
public struct CreateCheckoutResponse: Decodable, Hashable {
    public let order: OrderDetailedDto
    public let pspInstructions: PspInstructionsDto?
    public let wireInstructions: WireInstructionsDto?

    public init(
        order: OrderDetailedDto,
        pspInstructions: PspInstructionsDto?,
        wireInstructions: WireInstructionsDto?
    ) {
        self.order = order
        self.pspInstructions = pspInstructions
        self.wireInstructions = wireInstructions
    }
}
