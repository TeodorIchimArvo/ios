//
//  PropertyDetailStrategySection.swift
//  Arvo
//
//  Created by Farid Shabonov on 21.02.2026.
//

import DesignSystem
import Networking
import SwiftUI

// MARK: - What Investors Should Expect

struct PropertyDetailWhatInvestorsShouldExpectSection: View {
    var body: some View {
        StepCardCarousel(steps: [
            StepCardModel(
                stepNumber: 1,
                totalSteps: 4,
                title: "Make an Investment",
                description: "Credit Card or Bank Wire",
                illustration: Image.stepCardSteps
            ),
            StepCardModel(
                stepNumber: 2,
                totalSteps: 4,
                title: "Leave the purchasing logistics to us",
                description: "We handle the purchase, transfer the Title Deed, and issue your SPV shares.",
                illustration: Image.stepCardAgreement
            ),
            StepCardModel(
                stepNumber: 3,
                totalSteps: 4,
                title: "Earn a Monthly Rental Return",
                description: "Effortless income - rental payments land directly in your Arvo Wallet.",
                illustration: Image.stepCardCalendar
            ),
            StepCardModel(
                stepNumber: 4,
                totalSteps: 4,
                title: "Earn from Value Growth",
                description: "Your property will be valued with reports available every quarter.",
                illustration: Image.stepCardGrowth
            ),
        ])
    }
}

// MARK: - Exit Strategy Section

struct PropertyDetailExitStrategySection: View {
    let exitYears: Int

    var body: some View {
        ExitStrategyCard(
            title: "Exit Strategy",
            description: "We encourage a holding period of \(exitYears) years to avoid short term price volatility, but if you want to exit early there are two options for exits:",
            options: [
                ExitOptionModel(
                    icon: Image.exitSale,
                    title: "Early Property Sale",
                    description: "Investors can initiate a governance proposal to sell the property at any time.",
                    isInitiallyExpanded: true,
                    onReadMoreTapped: nil
                ),
                ExitOptionModel(
                    icon: Image.exitWindows,
                    title: "Bi-Annual Exit Windows",
                    description: "Exit windows are available every six months, allowing investors to sell their shares at market value.",
                    isInitiallyExpanded: false,
                    onReadMoreTapped: nil
                ),
            ]
        )
    }
}

// MARK: - Funding Timeline Section

struct PropertyDetailFundingTimelineSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Funding Timeline")
                .font(.blinkerSemiBold(size: 20))
                .foregroundStyle(Color.textVeryDark)

            TimeLine(items: fundingTimelineItems)
                .padding(16)
                .background(Color.white)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
                )
        }
    }

    private var fundingTimelineItems: [TimelineItem] {
        [
            .init(title: "Establishing an SPV", date: Date(timeIntervalSince1970: 1_713_148_800), status: .upcoming),
            .init(title: "Title Deed Transfer and Share Issuance", date: Date(timeIntervalSince1970: 1_713_148_800), status: .upcoming),
            .init(title: "First Rental Payment", date: Date(timeIntervalSince1970: 1_714_555_012), status: .upcoming),
        ]
    }
}

// MARK: - Investment Strategy Section

struct PropertyDetailInvestmentStrategySection: View {
    @Binding var selectedTab: Int
    let property: PropertyDetailsModel?

    private let tabs: [AdditionalInfoTabModel] = [
        AdditionalInfoTabModel(
            title: "Investment Strategy",
            selectedColor: .tabBlue,
            headerImageName: "infoCardChartPlus",
            headerIconName: "infoCardChartPlusIcon",
            iconColor: .infoCardIconBlue
        ),
        AdditionalInfoTabModel(
            title: "Financials",
            selectedColor: .tabYellow,
            headerImageName: "infoCardDiamond",
            headerIconName: "infoCardDiamondIcon",
            iconColor: .infoCardIconGold
        ),
        AdditionalInfoTabModel(
            title: "Next Steps",
            selectedColor: .tabGreen,
            headerImageName: "infoCardMap",
            headerIconName: "infoCardMapIcon",
            iconColor: .infoCardIconGreen
        ),
    ]

    var body: some View {
        AdditionalInfoTabsView(
            tabs: tabs,
            selectedIndex: $selectedTab
        ) {
            ZStack(alignment: .topLeading) {
                VStack(alignment: .leading, spacing: 12) {
                    investmentStrategyContent
                }
                .opacity(selectedTab == 0 ? 1 : 0)

                VStack(alignment: .leading, spacing: 12) {
                    financialsContent
                }
                .opacity(selectedTab == 1 ? 1 : 0)

                VStack(alignment: .leading, spacing: 12) {
                    nextStepsContent
                }
                .opacity(selectedTab == 2 ? 1 : 0)
            }
        }
    }

    // MARK: - Tab Content

    private var investmentStrategyContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("High Yield Properties")
                .font(.blinkerSemiBold(size: 16))
                .foregroundStyle(Color.textVeryDarkGray)
            Text("Properties designed to maximize rental income by offering higher-than-average rental yields.")
                .font(.blinker(size: 12))
                .foregroundStyle(Color.textDarkBrownGray)
            Text("Prime Location")
                .font(.blinkerSemiBold(size: 16))
                .foregroundStyle(Color.textVeryDarkGray)
            Text(
                property.map {
                    "\($0.name) is a residential complex made up of mid-rise buildings and located along a prime Dubai community boulevard."
                } ?? "This property is located in a prime Dubai community."
            )
            .font(.blinker(size: 12))
            .foregroundStyle(Color.textDarkBrownGray)
        }
    }

    private var financialsContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            rentalReturnSection
            projectedReturnSection
        }
    }

    private var rentalReturnSection: some View {
        let grossYield = property?.annualGrossYield ?? 5.5
        let netRentalReturn = grossYield - 1.5
        return financialsSection(title: "Rental Return") {
            financialsRow(label: "Annual Rental Return", value: String(format: "%.1f%%", grossYield))
            financialsRow(label: "Annual Costs", value: "1.5%")
            financialsRow(label: "Annual Net Rental Return", value: String(format: "%.1f%%", netRentalReturn))
        }
    }

    private var projectedReturnSection: some View {
        let grossYield = property?.annualGrossYield ?? 5.5
        let netRentalReturn = grossYield - 1.5
        let annualValueGrowth = property?.estimatedCapitalAppreciation ?? 4.5
        let annualTotalReturn = netRentalReturn + annualValueGrowth
        let fiveYearReturn = annualTotalReturn * 5
        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Text("Projected Return")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundStyle(Color.textVeryDarkGray)
                    .frame(maxWidth: .infinity, alignment: .leading)
                documentExternalLink(label: "English")
                documentExternalLink(label: "عربي")
            }
            financialsRow(label: "Annual Value Growth", value: String(format: "%.1f%%", annualValueGrowth))
            financialsRow(label: "Annual Total Return", value: String(format: "%.1f%%", annualTotalReturn))
            financialsRow(label: "5 Year Return", value: String(format: "%.1f%%", fiveYearReturn))
        }
    }

    private func financialsSection<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.blinkerSemiBold(size: 16))
                .foregroundStyle(Color.textVeryDarkGray)
            content()
        }
    }

    private func financialsRow(label: String, value: String) -> some View {
        HStack(spacing: 0) {
            Text(label)
                .font(.blinker(size: 12))
                .foregroundStyle(Color.textVeryDarkGray)
            Spacer()
            Text(value)
                .font(.blinkerSemiBold(size: 12))
                .foregroundStyle(Color.textVeryDarkGray)
        }
    }

    private var nextStepsContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            rentalPaymentSection
            ownershipDocumentsSection
        }
    }

    private var rentalPaymentSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("1st Rental Payment")
                .font(.blinkerSemiBold(size: 16))
                .foregroundStyle(Color.textVeryDarkGray)

            HStack(spacing: 8) {
                guaranteedBadge
                Text("60 Days after Funding Closes")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.guaranteedTextGreen)
            }
        }
    }

    private var guaranteedBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: "checkmark.shield")
                .resizable()
                .scaledToFit()
                .frame(width: 18, height: 18)
                .foregroundStyle(Color.guaranteedTextGreen)
            Text("Guaranteed")
                .font(.blinkerSemiBold(size: 12))
                .foregroundStyle(Color.guaranteedTextGreen)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .background(Color.guaranteedBadgeBackground)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var ownershipDocumentsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Receive Ownership Documents")
                .font(.blinkerSemiBold(size: 16))
                .foregroundStyle(Color.textVeryDarkGray)

            documentLinkRow(name: "Copy of the Title Deed")
            documentLinkRow(name: "Share Certificate")
        }
    }

    private func documentLinkRow(name: String) -> some View {
        HStack {
            HStack(spacing: 4) {
                Text(name)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.outline1)
                Text("Sample")
                    .font(.blinker(size: 12))
                    .foregroundStyle(Color.outline1)
            }

            Spacer()

            HStack(spacing: 8) {
                documentExternalLink(label: "English")
                documentExternalLink(label: "عربي")
            }
        }
    }

    private func documentExternalLink(label: String) -> some View {
        HStack(spacing: 4) {
            Text(label)
                .font(.blinkerSemiBold(size: 12))
                .foregroundStyle(Color.textDarkBrownGray)
            Image(systemName: "arrow.up.right")
                .resizable()
                .scaledToFit()
                .frame(width: 16, height: 16)
                .foregroundStyle(Color.textDarkBrownGray)
        }
        .padding(2)
    }
}

// MARK: - Property Overview Section

struct PropertyDetailOverviewSection: View {
    let selectedTab: Int
    let property: PropertyDetailsModel?
    let propertyCard: PropertyCardModel
    let onViewMap: () -> Void
    @Binding var initialInvestment: Double
    @Binding var annualPropertyValueGrowth: Double
    @Binding var netRentalReturn: Double
    let projectedTotalReturn: Double
    let onViewChart: () -> Void
    let onCalculateReturns: () -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            investmentStrategyCard
                .opacity(selectedTab == 0 ? 1 : 0)
            financialsCard
                .opacity(selectedTab == 1 ? 1 : 0)
            nextStepsCard
                .opacity(selectedTab == 2 ? 1 : 0)
        }
    }

    // MARK: - Cards

    private var investmentStrategyCard: some View {
        InvestmentStrategyCard(
            title: "Property Overview",
            propertyName: property?.name ?? "",
            overview: property?.description ?? " is a residential complex in a prime Dubai community.",
            tabs: investmentStrategyTabsData,
            documents: investmentStrategyDocuments,
            onExpandMap: onViewMap
        ) {
            PropertyDetailMiniMapView(coordinate: propertyCard.coordinate)
        }
    }

    private var investmentStrategyDocuments: [InvestmentStrategyDocumentItem] {
        guard let documents = property?.documents, !documents.isEmpty else { return [] }
        return documents.enumerated().map { index, doc in
            InvestmentStrategyDocumentItem(
                title: index == 0 ? "Investment Memo" : doc.title,
                badge: index == 0 ? nil : "Sample",
                description: index == 0 ? property?.name : doc.subtitle
            )
        }
    }

    private var financialsCard: some View {
        VStack(alignment: .leading, spacing: 24) {
            FinancialsCard(
                tabs: financialsTabsData,
                documents: investmentStrategyDocuments,
                footerNote: "Estimate for the first year of ownership"
            )
            .zIndex(1)

            Divider()

            beatsAverageSection

            inlineCalculatorSection
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.sand8, lineWidth: 1)
                )
        )
    }

    // MARK: - "How this Property Beats the Average"

    private var beatsAverageSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("How this Property Beats the Average")
                .font(.blinkerSemiBold(size: 18))
                .foregroundStyle(Color.textVeryDarkGray)

            comparisonCardContainer {
                VStack(alignment: .leading, spacing: 12) {
                    comparisonCardHeader(icon: Image.financialsPricePerSqFt, title: "Price per Sq. Ft.")
                    VStack(spacing: 6) {
                        comparisonRow(label: "Avg. in Tower", value: "2,194 AED", isHighlighted: false)
                        comparisonRow(label: "This property", value: pricePerSqFt, isHighlighted: true)
                    }
                }
            }

            comparisonCardContainer {
                VStack(alignment: .leading, spacing: 12) {
                    comparisonCardHeader(icon: Image.financialsHighOccupancy, title: "High Occupancy")
                    VStack(spacing: 6) {
                        comparisonRow(label: "Avg. in Area", value: "80%", isHighlighted: false)
                        comparisonRow(label: "This property", value: "95%", isHighlighted: true)
                    }
                }
            }

            comparisonCardContainer {
                VStack(alignment: .leading, spacing: 12) {
                    comparisonCardHeader(icon: Image.financialsLowMaintenance, title: "Low Maintenance")
                    Text("Apartment was recently renovated and requires less upkeep costs")
                        .font(.blinker(size: 16))
                        .foregroundStyle(Color.sand5)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    private func comparisonCardContainer<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(12)
            .background(Color.cardBackgroundLight)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.sand8, lineWidth: 1)
            )
    }

    private func comparisonCardHeader(icon: Image, title: String) -> some View {
        HStack(spacing: 8) {
            icon
                .resizable()
                .scaledToFit()
                .frame(height: 24)
                .foregroundStyle(Color.textDarkBrownGray)
            Text(title)
                .font(.blinkerSemiBold(size: 16))
                .foregroundStyle(Color.textDarkBrownGray)
        }
        .frame(height: 32)
    }

    private func comparisonRow(label: String, value: String, isHighlighted: Bool) -> some View {
        HStack {
            Text(label)
                .font(.blinker(size: 14))
                .foregroundStyle(Color.textVeryDarkGray)
            Spacer()
            Text(value)
                .font(.blinkerSemiBold(size: 18))
                .foregroundStyle(isHighlighted ? Color.statusSuccessGreenAlt : Color.textVeryDarkGray)
        }
    }

    // MARK: - Investment Calculator

    private var inlineCalculatorSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Investment Calculator")
                .font(.blinkerSemiBold(size: 18))
                .foregroundStyle(Color.textVeryDarkGray)

            VStack(spacing: 18) {
                calculatorStepperRow(
                    title: "Initial Investment",
                    prefix: "AED",
                    value: formattedInvestmentAmount,
                    onDecrement: {
                        guard initialInvestment > 0 else { return }
                        initialInvestment = max(0, initialInvestment - 100)
                        onCalculateReturns()
                    },
                    onIncrement: {
                        initialInvestment += 100
                        onCalculateReturns()
                    }
                )

                calculatorStepperRow(
                    title: "Annual Property Value Growth,",
                    suffix: "%",
                    value: "\(Int(annualPropertyValueGrowth))",
                    onDecrement: {
                        guard annualPropertyValueGrowth > 0 else { return }
                        annualPropertyValueGrowth = max(0, annualPropertyValueGrowth - 1)
                        onCalculateReturns()
                    },
                    onIncrement: {
                        annualPropertyValueGrowth += 1
                        onCalculateReturns()
                    }
                )

                calculatorStepperRow(
                    title: "Net Rental Return",
                    suffix: "%",
                    value: String(format: "%.1f", netRentalReturn),
                    onDecrement: {
                        guard netRentalReturn > 0 else { return }
                        netRentalReturn = max(0, netRentalReturn - 0.1)
                        onCalculateReturns()
                    },
                    onIncrement: {
                        netRentalReturn += 0.1
                        onCalculateReturns()
                    }
                )
            }

            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Projected Total Return of")
                        .font(.blinker(size: 14))
                        .foregroundStyle(Color.textVeryDarkGray)
                    (
                        Text(formattedProjectedTotalReturn)
                            .font(.blinkerSemiBold(size: 24))
                            .foregroundStyle(Color.statusSuccessGreenAlt)
                        + Text(" in 5 years")
                            .font(.blinkerSemiBold(size: 24))
                            .foregroundStyle(Color.textVeryDarkGray)
                    )
                }

                Button(action: onViewChart) {
                    Text("View Chart")
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundStyle(Color.textVeryDarkGray)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func calculatorStepperRow(
        title: String,
        prefix: String? = nil,
        suffix: String? = nil,
        value: String,
        onDecrement: @escaping () -> Void,
        onIncrement: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.blinker(size: 14))
                .foregroundStyle(Color.textVeryDarkGray)

            HStack(spacing: 8) {
                Button(action: onDecrement) {
                    Image(systemName: "minus")
                        .foregroundStyle(Color.white)
                        .frame(width: 36, height: 36)
                        .background(Color.sand7)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }
                .buttonStyle(.plain)

                HStack(spacing: prefix != nil ? 8 : 2) {
                    if let prefix {
                        Text(prefix)
                            .font(.blinkerSemiBold(size: 18))
                            .foregroundStyle(Color.sand5)
                    }
                    Text(value)
                        .font(.blinkerSemiBold(size: 18))
                        .foregroundStyle(Color.textVeryDark)
                    if let suffix {
                        Text(suffix)
                            .font(.blinkerSemiBold(size: 18))
                            .foregroundStyle(Color.sand5)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .center)

                Button(action: onIncrement) {
                    Image(systemName: "plus")
                        .foregroundStyle(Color.white)
                        .frame(width: 36, height: 36)
                        .background(Color.sand7)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 4)
            .padding(.vertical, 10)
            .background(Color.cardBackgroundLight)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    // MARK: - Computed Values

    private var pricePerSqFt: String {
        guard let property, property.size > 0 else { return "N/A" }
        let ppf = property.price / property.size
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return (formatter.string(from: NSNumber(value: ppf)) ?? "\(Int(ppf))") + " AED"
    }

    private var formattedInvestmentAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: initialInvestment)) ?? "\(Int(initialInvestment))"
    }

    private var formattedProjectedTotalReturn: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "AED"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: projectedTotalReturn)) ?? "AED \(Int(projectedTotalReturn))"
    }

    private var nextStepsCard: some View {
        NextStepsCard(
            title: "Next Steps",
            steps: [
                NextStepItem(
                    title: "Receive Property Documents",
                    description: "All investors receive share certificates, issued in their name, representing ownership in the company that holds the Title Deed for this property.",
                    illustration: Image.nextStepsDocument
                ),
                NextStepItem(
                    title: "Automatic Rent Payments",
                    description: "Payments are sent monthly directly to your Bricks wallet. Reinvest or Withdraw, do anything you like!",
                    illustration: Image.nextStepsRentPayment
                ),
                NextStepItem(
                    title: "Transparency throughout",
                    description: "Any commercial contracts or invoices charged to the property will be available in real time!",
                    illustration: Image.nextStepsTransparency
                ),
                NextStepItem(
                    title: "Be an owner, without the hassle",
                    description: "As an owner, you enjoy rental income and Value Growth from the Dubai real estate market without ever having to manage the logistics.",
                    illustration: Image.nextStepsOwnership
                ),
            ],
            documents: investmentStrategyDocuments,
            questionText: "Have more questions about this property?",
            ctaTitle: "Message Us",
            onCTA: { }
        )
    }

    // MARK: - Tab Data

    private var investmentStrategyTabsData: [InvestmentStrategyTabContent] {
        [
            InvestmentStrategyTabContent(
                title: "Investment Strategy",
                rows: [
                    InvestmentStrategyRowItem(
                        title: "High Yield",
                        description: "Properties designed to maximize rental income by offering higher-than-average Rental Returns.",
                        illustration: Image.highYieldBricks
                    ),
                    InvestmentStrategyRowItem(
                        title: "Historically high occupancy rates",
                        description: "Historically high occupancy rates indicate strong demand and consistent cash flow, making real estate investments more stable and profitable."
                    ),
                    InvestmentStrategyRowItem(
                        title: "Reputable Developer",
                        description: "Reputable developers enhance real estate value by ensuring quality construction, timely delivery, and strong buyer confidence, leading to higher property prices."
                    ),
                ]
            ),
            InvestmentStrategyTabContent(
                title: "Leasing Strategy",
                rows: [
                    InvestmentStrategyRowItem(
                        title: "Long-term Leases",
                        description: "Properties secured with long-term tenants provide stable and predictable rental income over extended holding periods."
                    ),
                ]
            ),
        ]
    }

    private var financialsTabsData: [FinancialTab] {
        guard let property = property else { return [] }
        let price = property.price
        let transactionCosts = price * 0.125
        let investmentCost = price + transactionCosts
        let grossRentalIncome = price * (property.annualGrossYield / 100.0)
        let annualCosts = price * 0.015
        let netRentalIncome = grossRentalIncome - annualCosts

        return [
            FinancialTab(
                title: "Property Cost",
                rows: [
                    FinancialRowItem(label: "Property Price", value: formatCurrency(price, currency: "AED")),
                    FinancialRowItem(label: "Transaction Costs", value: formatCurrency(transactionCosts, currency: "AED")),
                    FinancialRowItem(label: "Investment Cost", value: formatCurrency(investmentCost, currency: "AED"), valueColor: .statusSuccessGreenAlt),
                ]
            ),
            FinancialTab(
                title: "Rental Income (Year 1)",
                rows: [
                    FinancialRowItem(label: "Gross Rental Income", value: formatCurrency(grossRentalIncome, currency: "AED")),
                    FinancialRowItem(label: "Annual Costs", value: formatCurrency(annualCosts, currency: "AED")),
                    FinancialRowItem(label: "Net Rental Income", value: formatCurrency(netRentalIncome, currency: "AED"), valueColor: .statusSuccessGreenAlt),
                ]
            ),
        ]
    }

    private func formatCurrency(_ value: Double, currency: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "\(currency) \(value)"
    }
}
