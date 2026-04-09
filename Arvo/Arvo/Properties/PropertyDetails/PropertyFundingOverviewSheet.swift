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

    var body: some View {
        VStack(spacing: 0) {
            headerBar
            ScrollView {
                contentSection
                    .padding(16)
            }
            .scrollIndicators(.hidden)
            footerBar
        }
    }

    // MARK: - Header

    private var headerBar: some View {
        HStack {
            Text("Property Funding")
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
            propertySourcingCard
            ownershipSetupCard
            propertySetupCard
            totalsCard
        }
    }

    // MARK: - Government & Regulatory Fees

    private var governmentFeesCard: some View {
        let price = property?.price ?? 0
        let dldFees = price * 0.04 + price * 0.005 + price * 0.002
        let dldTrusteeFee = 6000.0
        let kycFee = 2875.0

        return FinancialBreakdownCard(
            headerIcon: Image(systemName: "building.columns"),
            title: "Government & Regulatory Fees",
            subtitle: "Fees for property transfer and compliance requirements",
            headerStyle: .compact,
            rows: [
                FinancialRowItem(label: "DLD fees", value: formatAmount(dldFees), onInfoTapped: { }),
                FinancialRowItem(label: "DLD trustee fee", value: formatAmount(dldTrusteeFee), onInfoTapped: { }),
                FinancialRowItem(label: "KYC fee", value: formatAmount(kycFee), onInfoTapped: { }),
            ]
        )
    }

    // MARK: - Property Sourcing

    private var propertySourcingCard: some View {
        let price = property?.price ?? 0
        let brokerageFee = price * 0.02

        return FinancialBreakdownCard(
            headerIcon: Image(systemName: "chart.line.uptrend.xyaxis"),
            title: "Property Sourcing",
            subtitle: "Fees for sourcing the investment",
            headerStyle: .compact,
            rows: [
                FinancialRowItem(label: "Brokerage fee", value: formatAmount(brokerageFee), onInfoTapped: { }),
            ]
        )
    }

    // MARK: - Ownership Setup

    private var ownershipSetupCard: some View {
        let difcSpvSetup = 6515.0

        return FinancialBreakdownCard(
            headerIcon: Image(systemName: "key"),
            title: "Ownership Setup",
            subtitle: "Costs of legal setup for property holding",
            headerStyle: .compact,
            rows: [
                FinancialRowItem(label: "DIFC SPV setup", value: formatAmount(difcSpvSetup), onInfoTapped: { }),
            ]
        )
    }

    // MARK: - Property Setup

    private var propertySetupCard: some View {
        let furnishing = 30000.0
        let valuationListing = 2720.0
        let maintenanceBudget = 20000.0
        let reserveFund = 13000.0

        return FinancialBreakdownCard(
            headerIcon: Image(systemName: "wallet.bifold"),
            title: "Property Setup",
            subtitle: "Cost of property preparation for listing",
            headerStyle: .compact,
            rows: [
                FinancialRowItem(label: "Furnishing", value: formatAmount(furnishing), onInfoTapped: { }),
                FinancialRowItem(label: "Valuation & listing", value: formatAmount(valuationListing), onInfoTapped: { }),
                FinancialRowItem(label: "Maintenance budget", value: formatAmount(maintenanceBudget), onInfoTapped: { }),
                FinancialRowItem(label: "Reserve fund", value: formatAmount(reserveFund), onInfoTapped: { }),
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
                FinancialRowItem(label: "Arvo 1.5% fee", value: formatAmount(arvoFee), onInfoTapped: { }),
                FinancialRowItem(label: "VAT", value: formatAmount(vat), onInfoTapped: { }),
            ],
            summaryLabel: "Total transaction costs",
            summaryValue: formatAmount(totalTransactionCosts),
            summaryBackgroundColor: .secondaryGreen5
        )
    }

    // MARK: - Footer

    private var footerBar: some View {
        VStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.gray)
                .frame(width: 64, height: 4)
        }
        .padding(.top, 6)
        .padding(.bottom, 12)
    }

    // MARK: - Helpers

    private func formatAmount(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
    }
}

// MARK: - Preview

#if DEBUG
#Preview("Property Funding Overview") {
    PropertyFundingOverviewSheet(property: PropertyDetailsModel.mockProperty)
        .background(Color.uiBackground)
}
#endif
