//
//  CartItem.swift
//  Networking
//
//  Models for the backend-core cart endpoints
//  (`GET/POST/DELETE /api/v1/cart-items`, `DELETE /api/v1/cart-items/{id}`).
//

import CommonDTO
import Foundation

/// Request body for `POST /api/v1/cart-items`.
public struct AddCartItemRequest: Codable, Hashable {
    public let propertyId: UUID
    public let amount: PositiveWholeAedMoneyValue

    public init(propertyId: UUID, amount: PositiveWholeAedMoneyValue) {
        self.propertyId = propertyId
        self.amount = amount
    }
}

/// Mirrors `InvestmentPropertySummaryDto` — the property snapshot embedded
/// in cart items, orders, and investments.
public struct InvestmentPropertySummaryDto: Codable, Hashable {
    public let id: UUID
    public let title: String
    public let sizeSqft: Double
    public let sizeSqm: Double
    public let bedrooms: Int
    public let investmentStrategy: PropertyInvestmentStrategyDto
    public let primaryImageUrl: String

    public init(
        id: UUID,
        title: String,
        sizeSqft: Double,
        sizeSqm: Double,
        bedrooms: Int,
        investmentStrategy: PropertyInvestmentStrategyDto,
        primaryImageUrl: String
    ) {
        self.id = id
        self.title = title
        self.sizeSqft = sizeSqft
        self.sizeSqm = sizeSqm
        self.bedrooms = bedrooms
        self.investmentStrategy = investmentStrategy
        self.primaryImageUrl = primaryImageUrl
    }
}

/// Mirrors `InvestmentFundingDto` — minimal funding snapshot embedded with cart items.
public struct InvestmentFundingDto: Codable, Hashable {
    public let id: UUID
    public let state: BackendPropertyFundingState
    public let remainingAmount: MoneyValue

    public init(id: UUID, state: BackendPropertyFundingState, remainingAmount: MoneyValue) {
        self.id = id
        self.state = state
        self.remainingAmount = remainingAmount
    }
}

/// Mirrors `InvestmentEligibilityDto` — explains what can still be invested
/// for a property given the user's KYC, share limits, funding limits, etc.
public struct InvestmentEligibilityDto: Codable, Hashable {
    public let userId: UUID
    public let propertyId: UUID
    public let requestedAmount: MoneyValue?
    public let investableAmount: MoneyValue
    public let minInvestableAmount: MoneyValue
    public let maxInvestableAmount: MoneyValue
    public let shareLimitAmount: MoneyValue
    public let fundingLimitAmount: MoneyValue
    public let annualLimitAmount: MoneyValue
    public let violations: [InvestmentEligibilityViolationCode]

    public init(
        userId: UUID,
        propertyId: UUID,
        requestedAmount: MoneyValue?,
        investableAmount: MoneyValue,
        minInvestableAmount: MoneyValue,
        maxInvestableAmount: MoneyValue,
        shareLimitAmount: MoneyValue,
        fundingLimitAmount: MoneyValue,
        annualLimitAmount: MoneyValue,
        violations: [InvestmentEligibilityViolationCode]
    ) {
        self.userId = userId
        self.propertyId = propertyId
        self.requestedAmount = requestedAmount
        self.investableAmount = investableAmount
        self.minInvestableAmount = minInvestableAmount
        self.maxInvestableAmount = maxInvestableAmount
        self.shareLimitAmount = shareLimitAmount
        self.fundingLimitAmount = fundingLimitAmount
        self.annualLimitAmount = annualLimitAmount
        self.violations = violations
    }
}

/// Mirrors `CartItemDetailedDto` — what the list endpoint returns.
public struct CartItemDetailedDto: Codable, Hashable {
    public let id: UUID
    public let amount: MoneyValue
    public let createdAt: Date
    public let updatedAt: Date
    public let property: InvestmentPropertySummaryDto
    public let funding: InvestmentFundingDto
    public let investmentEligibility: InvestmentEligibilityDto

    public init(
        id: UUID,
        amount: MoneyValue,
        createdAt: Date,
        updatedAt: Date,
        property: InvestmentPropertySummaryDto,
        funding: InvestmentFundingDto,
        investmentEligibility: InvestmentEligibilityDto
    ) {
        self.id = id
        self.amount = amount
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.property = property
        self.funding = funding
        self.investmentEligibility = investmentEligibility
    }
}
