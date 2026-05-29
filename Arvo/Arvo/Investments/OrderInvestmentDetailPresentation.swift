//
//  OrderInvestmentDetailPresentation.swift
//  Arvo
//
//  Render-ready projection of `OrderDetailedDto` for the order/investment
//  detail screen. The `OrderInvestmentDetailPresentationMapper` builds it,
//  keeping the view free of branching logic and the view model free of
//  mapping code.
//

import CommonDomain
import CommonDTO
import DesignSystem
import Foundation
import Networking
import SwiftUI

// MARK: - Row Models

/// One card in the Properties section: thumbnail + name + "invested / total"
/// funding + a per-property funding status pill.
struct PropertyRowPresentation: Identifiable {
    let id: UUID
    let imageURL: URL?
    let name: String
    let investedValue: Double
    let totalValue: Double
    let statusText: String
    let statusDotColor: Color
    let investmentStrategy: InvestmentStrategy?
}

/// One row in the Payment Method section: icon + label + amount.
struct PaymentRowPresentation: Identifiable {
    /// Icon glyph shown in the leading chip. Maps to an SF Symbol in the view.
    enum Icon {
        case wire
        case rewards
        case card
        case wallet
        case applePay
        case googlePay
    }

    let id: UUID
    let icon: Icon
    let label: String
    let amountValue: Double
}

/// The collapsible Wire Transfer Details section. Optional on the screen:
/// `getOrder` does not return bank details, so this is `nil` for now and the
/// section is hidden. Populated later from the checkout `WireInstructionsDto`.
struct WireDetailsPresentation {
    let referenceCode: String
    let beneficiary: String
    let bankName: String
    let accountNumber: String
    let iban: String
    let swiftCode: String
    let branchName: String
    let beneficiaryName: String
}

// MARK: - Presentation Model

/// Pre-computed, render-ready projection of `OrderDetailedDto`. Keeps the
/// view free of branching logic and AmountFormatter calls.
struct OrderInvestmentDetailPresentation {

    // MARK: Header Card

    /// Title of the first property in the order.
    let propertyTitle: String
    /// Number of additional properties beyond the first, shown as a "+N" chip.
    /// Zero hides the chip.
    let extraPropertyCount: Int
    let statusPillText: String
    /// Colour of the order status pill's dot. The pill itself is a neutral
    /// white chip; only the dot carries the funding state's colour.
    let statusPillDotColor: Color
    let investmentTotalValue: Double

    // MARK: Properties Section

    let properties: [PropertyRowPresentation]

    // MARK: Payment Method Section

    let paymentMethods: [PaymentRowPresentation]

    // MARK: Wire Transfer Details Section

    let wireDetails: WireDetailsPresentation?

    // MARK: Details Section

    let investmentId: String
    let creationDateText: String

    // MARK: Transactions Section

    let transactionRows: [TransactionRowPresentation]

    // MARK: Cancel

    /// Whether the cancel footer should be shown. True when the first
    /// investment in the order is in a completed state (the backend
    /// enforces the 48-hour window independently).
    let showCancelFooter: Bool
    /// The `investmentId` of the first investment, used for the cancel call.
    let primaryInvestmentId: UUID?
}

// MARK: - Mapper

/// Builds an `OrderInvestmentDetailPresentation` from an `OrderDetailedDto`.
/// All mapping lives here so the view model stays free of projection logic.
struct OrderInvestmentDetailPresentationMapper {

    /// Resolved funding status for a property or for the whole order.
    private struct FundingStatus {
        let text: String
        let dotColor: Color
    }

    private let dateFormatter = DisplayDateFormatter()

    /// Projects an `OrderDetailedDto` into a render-ready presentation.
    /// - Parameters:
    ///   - dto: The detailed order returned by the backend.
    ///   - focusedInvestmentId: Optional id of the investment to treat as the
    ///     primary one within a multi-investment order.
    ///   - wireDetails: Optional bank details for the Wire Transfer Details
    ///     section. `getOrder` does not return these, so callers pass `nil`
    ///     unless they have the checkout `WireInstructionsDto`.
    func make(
        from dto: OrderDetailedDto,
        focusedInvestmentId: UUID?,
        wireDetails: WireDetailsPresentation? = nil
    ) -> OrderInvestmentDetailPresentation {
        let primaryInvestment = resolvedInvestment(from: dto.investments, focusedId: focusedInvestmentId)
        let orderStatus = orderFundingStatus(for: dto)

        return OrderInvestmentDetailPresentation(
            propertyTitle: primaryInvestment?.property.title ?? "",
            extraPropertyCount: max(0, dto.investments.count - 1),
            statusPillText: orderStatus.text,
            statusPillDotColor: orderStatus.dotColor,
            investmentTotalValue: majorUnits(of: dto.amount),
            properties: dto.investments.map(makePropertyRow),
            paymentMethods: makePaymentRows(from: dto.payment),
            wireDetails: wireDetails,
            investmentId: dto.id.uuidString,
            creationDateText: dateFormatter.string(from: dto.createdAt),
            transactionRows: dto.investments.map { makeTransactionRow(from: $0, orderCreatedAt: dto.createdAt) },
            showCancelFooter: primaryInvestment.map { $0.state == .completed } ?? false,
            primaryInvestmentId: primaryInvestment?.id
        )
    }

    // MARK: - Investment Resolution

    private func resolvedInvestment(
        from investments: [InvestmentDetailedDto],
        focusedId: UUID?
    ) -> InvestmentDetailedDto? {
        if let focusedId {
            return investments.first(where: { $0.id == focusedId }) ?? investments.first
        }
        return investments.first
    }

    // MARK: - Property Rows

    private func makePropertyRow(from investment: InvestmentDetailedDto) -> PropertyRowPresentation {
        let property = investment.property
        let invested = investment.totalInvestedAmount.map(majorUnits) ?? 0
        let total = majorUnits(of: investment.amount)
        let status = fundingStatus(invested: invested, total: total, isCancelled: investment.state == .cancelled)
        return PropertyRowPresentation(
            id: investment.id,
            imageURL: URL(string: property.primaryImageUrl),
            name: property.title,
            investedValue: invested,
            totalValue: total,
            statusText: status.text,
            statusDotColor: status.dotColor,
            investmentStrategy: strategy(from: property.investmentStrategy)
        )
    }

    // MARK: - Payment Rows

    /// Derives the payment rows from the single `PaymentDto`. When part of the
    /// order was paid with rewards, the rewards portion is split into its own
    /// row and the remainder stays on the primary-method row.
    private func makePaymentRows(from payment: PaymentDto?) -> [PaymentRowPresentation] {
        guard let payment else { return [] }
        let currency = payment.amount.currency
        let totalMinor = (payment.settledAmount ?? payment.amount).minorAmount
        let rewardsMinor = payment.rewardsInvestedAmount?.minorAmount ?? 0
        let primaryMinor = totalMinor - rewardsMinor

        var rows: [PaymentRowPresentation] = []
        if primaryMinor > 0 || rewardsMinor == 0 {
            rows.append(
                PaymentRowPresentation(
                    id: payment.id,
                    icon: icon(for: payment.method),
                    label: paymentMethodLabel(for: payment.method),
                    amountValue: majorUnits(minorAmount: primaryMinor, currency: currency)
                )
            )
        }
        if rewardsMinor > 0 {
            rows.append(
                PaymentRowPresentation(
                    id: payment.orderId,
                    icon: .rewards,
                    label: NSLocalizedString("order.detail.paymentMethod.rewards", comment: ""),
                    amountValue: majorUnits(minorAmount: rewardsMinor, currency: currency)
                )
            )
        }
        return rows
    }

    private func icon(for method: BackendPaymentMethod) -> PaymentRowPresentation.Icon {
        switch method {
        case .rewards:
            return .rewards
        case .wallet:
            return .wallet
        case .wire:
            return .wire
        case .card, .savedCard:
            return .card
        case .applePay:
            return .applePay
        case .googlePay:
            return .googlePay
        }
    }

    private func paymentMethodLabel(for method: BackendPaymentMethod) -> String {
        switch method {
        case .rewards:
            return NSLocalizedString("order.detail.paymentMethod.rewards", comment: "")
        case .wallet:
            return NSLocalizedString("order.detail.paymentMethod.wallet", comment: "")
        case .wire:
            return NSLocalizedString("order.detail.paymentMethod.wire", comment: "")
        case .card, .savedCard:
            return NSLocalizedString("order.detail.paymentMethod.card", comment: "")
        case .applePay:
            return NSLocalizedString("order.detail.paymentMethod.applePay", comment: "")
        case .googlePay:
            return NSLocalizedString("order.detail.paymentMethod.googlePay", comment: "")
        }
    }

    // MARK: - Funding Status

    private func orderFundingStatus(for dto: OrderDetailedDto) -> FundingStatus {
        let invested = dto.investments.reduce(0.0) { $0 + ($1.totalInvestedAmount.map(majorUnits) ?? 0) }
        let total = dto.investments.reduce(0.0) { $0 + majorUnits(of: $1.amount) }
        return fundingStatus(invested: invested, total: total, isCancelled: dto.state == .cancelled)
    }

    /// Derives a funding status from the invested / total amounts. Per-property
    /// "Awaiting Payment" / "Partially Funded" / "Funded" do not map to a single
    /// backend field, so they are derived here.
    private func fundingStatus(
        invested: Double,
        total: Double,
        isCancelled: Bool
    ) -> FundingStatus {
        if isCancelled {
            return FundingStatus(
                text: NSLocalizedString("order.detail.status.cancelled", comment: ""),
                dotColor: Color.textSub600
            )
        }
        if invested <= 0 {
            return FundingStatus(
                text: NSLocalizedString("order.detail.status.awaitingPayment", comment: ""),
                dotColor: Color.stateAwayBase
            )
        }
        if invested < total {
            return FundingStatus(
                text: NSLocalizedString("order.detail.status.partiallyFunded", comment: ""),
                dotColor: Color.stateVerifiedDark
            )
        }
        return FundingStatus(
            text: NSLocalizedString("order.detail.status.funded", comment: ""),
            dotColor: Color.successDark
        )
    }

    // MARK: - Transactions

    private func makeTransactionRow(
        from investment: InvestmentDetailedDto,
        orderCreatedAt: Date
    ) -> TransactionRowPresentation {
        TransactionRowPresentation(
            id: investment.id,
            title: NSLocalizedString("order.detail.transaction.rewards", comment: ""),
            dateText: dateFormatter.string(from: orderCreatedAt),
            amountValue: majorUnits(of: investment.amount),
            statusPillText: investmentPillText(for: investment.state),
            statusPillStyle: investmentPillStyle(for: investment.state)
        )
    }

    private func investmentPillText(for state: BackendInvestmentState) -> String {
        switch state {
        case .pending:
            return NSLocalizedString("order.detail.status.pending", comment: "")
        case .completed:
            return NSLocalizedString("order.detail.status.completed", comment: "")
        case .cancelled:
            return NSLocalizedString("order.detail.status.cancelled", comment: "")
        }
    }

    private func investmentPillStyle(for state: BackendInvestmentState) -> StatusPill.Style {
        switch state {
        case .pending:
            return .warning
        case .completed:
            return .success
        case .cancelled:
            return .neutral
        }
    }

    // MARK: - Mapping Helpers

    private func strategy(from dto: PropertyInvestmentStrategyDto) -> InvestmentStrategy {
        switch dto.name {
        case .balanced:
            return .balanced
        case .highGrowth:
            return .capitalAppreciation
        case .highYield:
            return .highYield
        case .fixAndFlip:
            return .highYield
        }
    }

    private func majorUnits(of money: MoneyValue) -> Double {
        Amount(minorUnits: money.minorAmount, currency: money.currency).majorUnitsValue
    }

    private func majorUnits(minorAmount: Int64, currency: String) -> Double {
        Amount(minorUnits: minorAmount, currency: currency).majorUnitsValue
    }
}
