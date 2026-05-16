//
//  PropertyFundingOverviewSheet.swift
//  Arvo
//
//  Created by Farid Shabonov on 29.03.2026.
//

import DesignSystem
import SwiftUI

// MARK: - Property Funding Overview Sheet

struct PropertyFundingOverviewSheet: View {
    let property: PropertyDetailsModel?

    @State private var activeInfoDrawer: InfoDrawerContent?

    var body: some View {
        VStack(spacing: 0) {
            headerBar
            ScrollView {
                contentSection
                    .padding(16)
            }
            .scrollIndicators(.hidden)
        }
        .infoDrawer($activeInfoDrawer)
    }

    // MARK: - Header

    private var headerBar: some View {
        HStack {
            Text("Transaction Costs")
                .font(.blinkerSemiBold(size: 24))
                .foregroundStyle(Color.textVeryDarkGray)
            Spacer()
        }
        .padding(16)
    }

    // MARK: - Content

    private var contentSection: some View {
        VStack(spacing: 12) {
            governmentFeesCard
            transactionClosingCard
            ownershipSetupCard
            propertySetupCard
            totalsCard
        }
    }

    // MARK: - Government & Regulatory

    private var governmentFeesCard: some View {
        let price = property?.price ?? 0
        let nocForDld = 0.0 // TODO: BE-driven; Figma mock shows 0 (conditional row)
        let dldFees = price * 0.04 + price * 0.005 + price * 0.002
        let dldTrusteeFee = 6000.0
        let kycFee = 2875.0

        return FinancialBreakdownCard(
            headerIcon: Image(systemName: "building.columns"),
            title: "Government & Regulatory",
            subtitle: "Fees for property transfer and compliance requirements",
            headerStyle: .compact,
            rows: [
                FinancialRowItem(
                    label: "NOC for DLD",
                    value: formatAmount(nocForDld),
                    onInfoTapped: { activeInfoDrawer = Self.nocForDldDrawer }
                ),
                FinancialRowItem(
                    label: "Dubai Land Department",
                    value: formatAmount(dldFees),
                    onInfoTapped: { activeInfoDrawer = Self.dubaiLandDepartmentDrawer }
                ),
                FinancialRowItem(
                    label: "Dubai Land Department trustee",
                    value: formatAmount(dldTrusteeFee),
                    onInfoTapped: { }
                ),
                FinancialRowItem(
                    label: "KYC Fee",
                    value: formatAmount(kycFee),
                    onInfoTapped: { activeInfoDrawer = Self.kycFeeDrawer }
                ),
            ]
        )
    }

    // MARK: - Transaction Closing

    private var transactionClosingCard: some View {
        let price = property?.price ?? 0
        let documentTransferCosts = 0.0 // TODO: BE-driven; Figma mock shows 0
        let purchaseBroker = price * 0.02
        let conveyancing = 2000.0

        return FinancialBreakdownCard(
            headerIcon: Image(systemName: "chart.line.uptrend.xyaxis"),
            title: "Transaction Closing",
            subtitle: "Costs of sourcing and closing the purchase",
            headerStyle: .compact,
            rows: [
                FinancialRowItem(
                    label: "Document Transfer Costs",
                    value: formatAmount(documentTransferCosts),
                    onInfoTapped: { activeInfoDrawer = Self.documentTransferCostsDrawer }
                ),
                FinancialRowItem(
                    label: "Purchase Broker",
                    value: formatAmount(purchaseBroker),
                    onInfoTapped: { activeInfoDrawer = Self.purchaseBrokerDrawer }
                ),
                FinancialRowItem(
                    label: "Conveyancing",
                    value: formatAmount(conveyancing),
                    onInfoTapped: { activeInfoDrawer = Self.conveyancingDrawer }
                ),
            ]
        )
    }

    // MARK: - Ownership Setup

    private var ownershipSetupCard: some View {
        let entitySetUp = 6515.0

        return FinancialBreakdownCard(
            headerIcon: Image(systemName: "key"),
            title: "Ownership Setup",
            subtitle: "Costs of legal setup for property holding",
            headerStyle: .compact,
            rows: [
                FinancialRowItem(
                    label: "Entity Set Up",
                    value: formatAmount(entitySetUp),
                    onInfoTapped: { activeInfoDrawer = Self.entitySetUpDrawer }
                ),
            ]
        )
    }

    // MARK: - Property Setup

    private var propertySetupCard: some View {
        let propertyBlocking = 500.0
        let renovations = 10000.0
        let furnishing = 30000.0
        let valuationListing = 2720.0
        let reserveFund = 13000.0

        return FinancialBreakdownCard(
            headerIcon: Image(systemName: "wallet.bifold"),
            title: "Property Setup",
            subtitle: "Cost of property preparation for listing",
            headerStyle: .compact,
            rows: [
                FinancialRowItem(
                    label: "Property Blocking",
                    value: formatAmount(propertyBlocking),
                    onInfoTapped: { activeInfoDrawer = Self.propertyBlockingDrawer }
                ),
                FinancialRowItem(
                    label: "Renovations",
                    value: formatAmount(renovations),
                    onInfoTapped: { activeInfoDrawer = Self.renovationsDrawer }
                ),
                FinancialRowItem(
                    label: "Furnishing",
                    value: formatAmount(furnishing),
                    onInfoTapped: { activeInfoDrawer = Self.furnishingDrawer }
                ),
                FinancialRowItem(
                    label: "Valuation & listing",
                    value: formatAmount(valuationListing),
                    onInfoTapped: { activeInfoDrawer = Self.valuationListingDrawer }
                ),
                FinancialRowItem(
                    label: "Reserve fund",
                    value: formatAmount(reserveFund),
                    onInfoTapped: { activeInfoDrawer = Self.reserveFundDrawer }
                ),
            ]
        )
    }

    // MARK: - Totals

    private var totalsCard: some View {
        let price = property?.price ?? 0
        let arvoFee = price * 0.015
        let vat = 50.0
        let totalTransactionCosts = price * 0.125

        return FinancialBreakdownCard(
            rows: [
                FinancialRowItem(
                    label: "Arvo 1.5% fee",
                    value: formatAmount(arvoFee),
                    onInfoTapped: { activeInfoDrawer = Self.arvoFeeDrawer }
                ),
                FinancialRowItem(
                    label: "UAE Value Added",
                    value: formatAmount(vat),
                    onInfoTapped: { activeInfoDrawer = Self.vatDrawer }
                ),
            ],
            summaryLabel: "Total transaction costs",
            summaryValue: formatAmount(totalTransactionCosts),
            summaryBackgroundColor: .secondaryGreen5
        )
    }

    // MARK: - Helpers

    private func formatAmount(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
    }

    // MARK: - Drawer Copy (verbatim Figma 123:42054)

    private static let nocForDldDrawer = InfoDrawerContent(
        title: "NOC for DLD",
        body: "A fee paid to the property's developer to issue a No Objection Certificate, which confirms all outstanding service charges are settled. The DLD will not process the title transfer without one, and the fee amount is set by the developer."
    )

    private static let dubaiLandDepartmentDrawer = InfoDrawerContent(
        title: "Dubai Land Department",
        body: "The 4% property transfer cost and a 580 AED Knowledge cost paid to the DLD to register the new title deed in the SPV's name. This is a government charge set by the DLD."
    )

    private static let kycFeeDrawer = InfoDrawerContent(
        title: "KYC Fee",
        body: "Covers the identity verification, AML screening, and sanctions checks Arvo is required to run on every investor. Charged once per property investment."
    )

    private static let documentTransferCostsDrawer = InfoDrawerContent(
        title: "Document Transfer Costs",
        body: "Covers the notarisation, translation, and certified copies required to register the transfer with the DLD. Separate from the broker and conveyancing fees."
    )

    private static let purchaseBrokerDrawer = InfoDrawerContent(
        title: "Purchase Broker",
        body: "Commission paid to the real estate broker who sourced and negotiated the property. Market standard on all Dubai property transactions."
    )

    private static let conveyancingDrawer = InfoDrawerContent(
        title: "Conveyancing",
        body: "Legal and administrative costs for preparing the transfer paperwork, running title checks, and handling the closing process with the DLD and the property developer."
    )

    private static let entitySetUpDrawer = InfoDrawerContent(
        title: "Entity Set Up",
        body: "One-off cost to incorporate the Special Purpose Vehicle (SPV) that legally holds the property on investors' behalf. Covers incorporation, annual license and director certification."
    )

    private static let propertyBlockingDrawer = InfoDrawerContent(
        title: "Property Blocking",
        body: "A one-off fee that applies only when the property is being purchased from a seller with an existing mortgage. It covers 'blocking' the property at the DLD while the seller's bank settles and releases the mortgage, which prevents the seller from listing or transferring the property to anyone else in the meantime."
    )

    private static let renovationsDrawer = InfoDrawerContent(
        title: "Renovations",
        body: "Budget for any repairs, refurbishment, or upgrades needed before the property is tenant-ready. Only applied when the property requires work beyond standard furnishing, and the scope is finalised before listing."
    )

    private static let furnishingDrawer = InfoDrawerContent(
        title: "Furnishing",
        body: "Budget to fully furnish and prepare the property so it is tenant-ready and can start generating rental income from day one. Scope of furnishing is finalised before the property is listed."
    )

    private static let valuationListingDrawer = InfoDrawerContent(
        title: "Valuation & listing",
        body: "Covers the independent valuation report plus professional photography and listing preparation."
    )

    private static let reserveFundDrawer = InfoDrawerContent(
        title: "Reserve fund",
        body: "A 1% contingency held inside the SPV to cover unexpected maintenance or repair costs. Any unused balance is reimbursed to investors at exit."
    )

    private static let arvoFeeDrawer = InfoDrawerContent(
        title: "Arvo 1.5% fee",
        body: "Arvo's one-time fee for sourcing the property, structuring the SPV, and onboarding investors."
    )

    private static let vatDrawer = InfoDrawerContent(
        title: "UAE Value Added",
        body: "Tax charged at 5% on the taxable components of this investment."
    )
}

// MARK: - Preview

#if DEBUG
#Preview("Property Funding Overview") {
    PropertyFundingOverviewSheet(property: PropertyDetailsModel.mockProperty)
        .background(Color.uiBackground)
}
#endif
