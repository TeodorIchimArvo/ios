//
//  PropertyDetailStrategySection.swift
//  Arvo
//
//  Created by Farid Shabonov on 21.02.2026.
//

import DesignSystem
import Networking
import SwiftUI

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
    struct Event {
        let title: String
        let date: Date
        let status: TimelineStatus
        let dateLabel: String
        let info: InfoDrawerContent?
    }

    let events: [Event]
    @State private var activeInfo: InfoDrawerContent?

    private var timelineItems: [TimelineItem] {
        events.map { event in
            TimelineItem(
                title: event.title,
                date: event.date,
                status: event.status,
                dateLabel: event.dateLabel,
                onInfoTapped: event.info.map { content in
                    { activeInfo = content }
                }
            )
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Funding Timeline")
                .font(.blinkerSemiBold(size: 20))
                .foregroundStyle(Color.textVeryDark)

            TimeLine(
                items: timelineItems,
                indicatorStyle: .ring,
                rowSpacing: 10,
                columnSpacing: 8
            )
            .padding(12)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(hex: "EBEBEB"), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.03), radius: 1, x: 0, y: 1)
        }
        .infoDrawer($activeInfo)
    }
}

// MARK: - Info Tabs Section

struct PropertyDetailInvestmentStrategySection: View {
    @Binding var selectedTab: Int
    let property: PropertyDetailsModel?
    var onCalculateInvestment: (() -> Void)?

    @State private var showFundingOverview = false
    @State private var activeInfoDrawer: InfoDrawerContent?
    @State private var selectedInvestmentTab = 0
    @State private var selectedExitTab = 0

    private static let propertyPriceDrawer = InfoDrawerContent(
        title: "Property Price",
        body: "This is the amount that is paid to purchase the property. This amount does not include any costs associated with closing the sale. A full cost breakdown is available in the Projections document."
    )
    private static let annualGrossRentDrawer = InfoDrawerContent(
        title: "Annual Gross Rent",
        body: "This is the amount received from the tenant for property rental. This amount does not include any costs, such as Service Charges and Maintenance related fees."
    )
    private static let serviceChargesDrawer = InfoDrawerContent(
        title: "Service Charges",
        body: "An annual cost paid to the building's management company for the upkeep of shared areas and facilities, typically covering: security, concierge, and landscaping. The rate is established by the Dubai Land Department."
    )
    private static let adminMgmtMaintenanceDrawer = InfoDrawerContent(
        title: "Admin., Mgmt. and Maintenance",
        body: "Administration fee for ongoing investment oversight and reporting, and the property management cost paid to the appointed management company for day-to-day upkeep, including tenant services, repairs, and routine maintenance of the unit."
    )

    private var isFunded: Bool {
        property?.fundingStatus.isFunded ?? false
    }

    private var tabs: [AdditionalInfoTabModel] {
        [
            AdditionalInfoTabModel(
                title: isFunded ? "What's Next" : "How It Works",
                selectedColor: .tabGreen,
                headerImageName: "infoCardChartPlus",
                headerIconName: "infoCardChartPlusIcon",
                iconColor: .infoCardIconGreen
            ),
            AdditionalInfoTabModel(
                title: "Financials",
                selectedColor: .tabYellow,
                headerImageName: "infoCardDiamond",
                headerIconName: "infoCardDiamondIcon",
                iconColor: .infoCardIconGold
            ),
            AdditionalInfoTabModel(
                title: "Investment and Exit",
                selectedColor: .tabBlue,
                headerImageName: "infoCardMap",
                headerIconName: "infoCardMapIcon",
                iconColor: .infoCardIconBlue
            ),
        ]
    }

    var body: some View {
        AdditionalInfoTabsView(
            tabs: tabs,
            selectedIndex: $selectedTab
        ) {
            VStack(alignment: .leading, spacing: 12) {
                switch selectedTab {
                case 0:
                    if isFunded {
                        whatsNextContent
                    } else {
                        howItWorksContent
                    }
                case 1:
                    financialsContent
                case 2:
                    investmentAndExitContent
                default:
                    EmptyView()
                }
            }
        }
        .sheet(isPresented: $showFundingOverview) {
            PropertyFundingOverviewSheet(property: property)
                .presentationDetents([.fraction(0.85)])
                .presentationDragIndicator(.visible)
                .presentationBackground(Color.uiBackground)
        }
        .infoDrawer($activeInfoDrawer)
    }

    // MARK: - Tab Content

    private var howItWorksContent: some View {
        VStack(alignment: .leading, spacing: 18) {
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
            .padding(12)
            .background(Color.cardBackgroundLight)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.cardOutlineBright, lineWidth: 1)
            )

            HStack(alignment: .top, spacing: 18) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Be an owner, without the hassle")
                        .font(.blinkerSemiBold(size: 14))
                        .foregroundStyle(Color.textDarkBrownGray)
                    Text("As an owner, you enjoy rental income and Value Growth from the Dubai real estate market without ever having to manage the logistics.")
                        .font(.blinker(size: 12))
                        .foregroundStyle(Color.textDarkBrownGray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image.nextStepsOwnership
                    .resizable()
                    .scaledToFit()
                    .frame(width: 65, height: 65)
            }
        }
    }

    private var whatsNextContent: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("What Investors Should Expect")
                .font(.blinkerSemiBold(size: 20))
                .foregroundStyle(Color.textVeryDarkGray)

            StepCardCarousel(steps: [
                StepCardModel(
                    stepNumber: 1,
                    totalSteps: 4,
                    title: "",
                    description: "Stay informed with the Property Timeline — where every key update, including commercial developments, is posted in real time.",
                    illustration: Image.stepCardMapWithComments,
                    layout: .bottomTrailing
                ),
                StepCardModel(
                    stepNumber: 2,
                    totalSteps: 4,
                    title: "",
                    description: "Track your SPV's financials — including cash balance and rental collections — at any time. Total transparency guaranteed.",
                    illustration: Image.stepCardGrowth,
                    layout: .bottomTrailing,
                    actionButton: StepCardActionButton(
                        title: "Track Here"
                    )
                ),
                StepCardModel(
                    stepNumber: 3,
                    totalSteps: 4,
                    title: "",
                    description: "Chat with your investment partners and align on strategies, returns, and exit timing.",
                    illustration: Image.stepCardCalendarWithBubbles,
                    layout: .bottomTrailing,
                    actionButton: StepCardActionButton(
                        title: "Open WhatsApp"
                    )
                ),
                StepCardModel(
                    stepNumber: 4,
                    totalSteps: 4,
                    title: "",
                    description: "Collaborate with your partners to assess the market and property valuation before deciding on your exit strategy. While we recommend holding for 5 years, early exit proposals are allowed after a minimum of 1 year.",
                    illustration: Image.stepCardMap,
                    layout: .bottomTrailing,
                    actionButton: StepCardActionButton(
                        title: "Property Forum",
                        isEnabled: false
                    )
                ),
            ])
            .padding(12)
            .background(Color.cardBackgroundLight)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.cardOutlineBright, lineWidth: 1)
            )
        }
    }

    @ViewBuilder
    private var financialsContent: some View {
        if let property {
            VStack(spacing: 24) {
                propertyCostCard(for: property)
                rentalIncomeCard(for: property)
                calculateInvestmentButton
            }
        }
    }

    private func propertyCostCard(for property: PropertyDetailsModel) -> some View {
        let price = property.price
        let transactionCosts = price * 0.125
        let investmentCost = price + transactionCosts

        return FinancialBreakdownCard(
            headerIcon: .propertyCostStepCard,
            title: "Property Cost",
            subtitle: "Estimate for the first year of ownership",
            rows: [
                FinancialRowItem(
                    label: "Property Price",
                    value: formatAmount(price),
                    onInfoTapped: { activeInfoDrawer = Self.propertyPriceDrawer }
                ),
                FinancialRowItem(
                    label: "Transaction Costs",
                    value: formatAmount(transactionCosts),
                    onInfoTapped: { showFundingOverview = true }
                ),
            ],
            summaryLabel: "Investment Cost",
            summaryValue: formatAmount(investmentCost)
        )
    }

    private func rentalIncomeCard(for property: PropertyDetailsModel) -> some View {
        let grossRent = property.price * (property.annualGrossYield / 100.0)
        let serviceCharges = property.price * 0.015
        let adminMaintenance = 100.0
        let netRentalReturn = grossRent - serviceCharges - adminMaintenance

        return FinancialBreakdownCard(
            headerIcon: .rentalIncomeStepCard,
            title: "Rental Income (Year One)",
            subtitle: "Estimate for the first year of ownership",
            rows: [
                FinancialRowItem(
                    label: "Annual Gross Rent",
                    value: formatAmount(grossRent),
                    onInfoTapped: { activeInfoDrawer = Self.annualGrossRentDrawer }
                ),
                FinancialRowItem(
                    label: "Service Charges",
                    value: formatAmount(serviceCharges),
                    onInfoTapped: { activeInfoDrawer = Self.serviceChargesDrawer }
                ),
                FinancialRowItem(
                    label: "Admin., Mgmt. and Maintenance",
                    value: formatAmount(adminMaintenance),
                    onInfoTapped: { activeInfoDrawer = Self.adminMgmtMaintenanceDrawer }
                ),
            ],
            summaryLabel: "Annual Net Rental Return",
            summaryValue: formatAmount(netRentalReturn)
        )
    }

    private var calculateInvestmentButton: some View {
        PrimaryButton(
            title: "Calculate Investment",
            style: .primary,
            iconName: "calculator",
            widthMode: .fullWidth,
            action: { onCalculateInvestment?() }
        )
    }

    private func formatAmount(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
    }

    // MARK: - Investment and Exit Content

    private var investmentAndExitContent: some View {
        VStack(alignment: .leading, spacing: 24) {
            investmentStrategySection
            exitSection
        }
    }

    // MARK: - Investment Strategy Sub-Section

    private var investmentStrategySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            underlineTabBar(
                tabs: ["Investment Strategy", "Leasing Strategy"],
                selectedIndex: $selectedInvestmentTab
            )

            switch selectedInvestmentTab {
            case 0:
                StepCardCarousel(steps: [
                    StepCardModel(
                        stepNumber: 1,
                        totalSteps: 3,
                        title: "High Yield",
                        description: "Properties designed to maximize rental income by offering higher-than-average Rental Returns.",
                        illustration: Image.highYieldBricks
                    ),
                    StepCardModel(
                        stepNumber: 2,
                        totalSteps: 3,
                        title: "Historically High Occupancy Rates",
                        description: "High occupancy rates indicate strong demand and stable investment returns.",
                        illustration: Image.highYieldBricks
                    ),
                    StepCardModel(
                        stepNumber: 3,
                        totalSteps: 3,
                        title: "Reputable Developer",
                        description: "Reputable developers increase property value through quality construction and buyer confidence.",
                        illustration: Image.highYieldBricks
                    ),
                ])
                .padding(12)
                .background(Color.cardBackgroundLight)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.cardOutlineBright, lineWidth: 1)
                )
            case 1:
                StepCardCarousel(steps: [
                    StepCardModel(
                        stepNumber: 1,
                        totalSteps: 2,
                        title: "Long Term Rental",
                        description: "The long-term rental strategy provides steady, passive income through annual contracts and long term tenants.",
                        illustration: Image.stepCardCalendar
                    ),
                    StepCardModel(
                        stepNumber: 2,
                        totalSteps: 2,
                        title: "Property Status",
                        description: "The property is currently rented and generates immediate income after transfer.",
                        illustration: Image.stepCardAgreement,
                        statusBadge: StepCardStatusBadge(
                            text: "Rented",
                            systemIconName: "checkmark.circle.fill",
                            textColor: .primaryGreen,
                            backgroundColor: .secondaryGreen4
                        ),
                        secondaryTitle: "Annual Rent",
                        currencyDisplay: StepCardCurrencyDisplay(
                            amount: 70_507,
                            color: .primaryGreen
                        )
                    ),
                ])
                .padding(12)
                .background(Color.cardBackgroundLight)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.cardOutlineBright, lineWidth: 1)
                )
            default:
                EmptyView()
            }
        }
    }

    // MARK: - Exit Sub-Section

    private var exitSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Exit")
                .font(.blinkerSemiBold(size: 20))
                .foregroundStyle(Color.textVeryDarkGray)

            VStack(alignment: .leading, spacing: 12) {
                underlineTabBar(
                    tabs: ["Property Sale", "Exit Windows"],
                    selectedIndex: $selectedExitTab
                )

                switch selectedExitTab {
                case 0:
                    propertySaleContent
                case 1:
                    exitWindowsContent
                default:
                    EmptyView()
                }
            }
        }
    }

    private var propertySaleContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 0) {
                VStack(alignment: .leading, spacing: 12) {
                    exitTags([("Long-Term", nil), ("Max return", "dollarsign.arrow.circlepath")])

                    VStack(alignment: .leading, spacing: 4) {
                        bulletPoint(
                            Text("Sell the entire property and exit at market value.")
                                .font(.blinker(size: 14))
                                .foregroundStyle(Color.textVeryDarkGray)
                        )
                        bulletPoint(
                            (Text("Available after 1 Year: Triggered")
                                .font(.blinker(size: 14))
                            + Text(" at 40% Return Target ")
                                .font(.blinkerSemiBold(size: 14))
                            + Text("or ")
                                .font(.blinker(size: 14))
                            + Text("via Investor Vote")
                                .font(.blinkerSemiBold(size: 14))
                            + Text(".")
                                .font(.blinker(size: 14)))
                            .foregroundStyle(Color.textVeryDarkGray)
                        )
                        bulletPoint(
                            Text("Best for long-term investors aiming to maximize returns.")
                                .font(.blinker(size: 14))
                                .foregroundStyle(Color.textVeryDarkGray)
                        )
                    }
                }
                .layoutPriority(1)

                Spacer(minLength: 8)

                Image.exitSale
                    .resizable()
                    .scaledToFit()
                    .frame(width: 74, height: 65)
            }

            readMoreButton
        }
    }

    private var exitWindowsContent: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 0) {
                VStack(alignment: .leading, spacing: 12) {
                    exitTags([("Flexible", nil), ("Bi-Annual", "calendar")])

                    VStack(alignment: .leading, spacing: 4) {
                        bulletPoint(
                            Text("Sell your shares at market value during exit windows.")
                                .font(.blinker(size: 14))
                                .foregroundStyle(Color.textVeryDarkGray)
                        )
                        bulletPoint(
                            (Text("Available ")
                                .font(.blinker(size: 14))
                            + Text("every 6 months")
                                .font(.blinkerSemiBold(size: 14))
                            + Text(" after the first year.")
                                .font(.blinker(size: 14)))
                            .foregroundStyle(Color.textVeryDarkGray)
                        )
                        bulletPoint(
                            Text("Best for investors who want periodic liquidity options.")
                                .font(.blinker(size: 14))
                                .foregroundStyle(Color.textVeryDarkGray)
                        )
                    }
                }
                .layoutPriority(1)

                Spacer(minLength: 8)

                Image.exitWindows
                    .resizable()
                    .scaledToFit()
                    .frame(width: 74, height: 65)
            }

            readMoreButton
        }
    }

    // MARK: - Exit Helpers

    private func exitTags(_ tags: [(String, String?)]) -> some View {
        HStack(spacing: 4) {
            ForEach(Array(tags.enumerated()), id: \.offset) { _, tag in
                exitTag(label: tag.0, iconName: tag.1)
            }
        }
    }

    private func exitTag(label: String, iconName: String?) -> some View {
        HStack(spacing: 4) {
            if let iconName {
                Image(systemName: iconName)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.textDarkBrownGray)
            }
            Text(label)
                .font(.blinkerSemiBold(size: 12))
                .foregroundStyle(Color.textDarkBrownGray)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 2)
        .background(Color.uiBackground)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private func bulletPoint(_ text: some View) -> some View {
        HStack(alignment: .top, spacing: 4) {
            Rectangle()
                .fill(Color.primaryOrange)
                .frame(width: 6, height: 6)
                .padding(.top, 6)
            text
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var readMoreButton: some View {
        Button(action: { }) {
            HStack(spacing: 4) {
                Text("Read More")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundStyle(Color.textVeryDarkGray)
                Image(systemName: "doc.text")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.textVeryDarkGray)
            }
            .padding(.horizontal, 16)
            .frame(height: 36)
            .background(Color.cardBackgroundLight)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.cardOutlineBright, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Underline Tab Bar

    private func underlineTabBar(
        tabs: [String],
        selectedIndex: Binding<Int>
    ) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(tabs.enumerated()), id: \.offset) { index, title in
                let isSelected = selectedIndex.wrappedValue == index
                Button(action: { selectedIndex.wrappedValue = index }) {
                    VStack(spacing: 0) {
                        Text(title)
                            .font(.blinkerSemiBold(size: 14))
                            .foregroundStyle(isSelected ? Color.textVeryDarkGray : Color.sand5)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)

                        Rectangle()
                            .fill(isSelected ? Color.primaryOrange : Color.outline1.opacity(0.4))
                            .frame(height: 2)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Property Overview Section

struct PropertyDetailOverviewSection: View {
    let selectedTab: Int
    let property: PropertyDetailsModel?
    let propertyCard: PropertyCardModel
    let onViewMap: () -> Void
    @Binding var initialInvestment: Double
    @Binding var holdingPeriod: Double
    @Binding var netRentalReturnPercent: Double
    @Binding var annualPropertyValueGrowthPercent: Double
    let rentalReturnAmount: Double
    let valueGrowthAmount: Double
    let totalReturnAmount: Double
    let onCalculateReturns: () -> Void

    var body: some View {
        switch selectedTab {
        case 0:
            howItWorksCard
        case 1:
            financialsCard
        case 2:
            investmentAndExitCard
        default:
            EmptyView()
        }
    }

    // MARK: - Cards

    private var howItWorksCard: some View {
        EmptyView()
    }

    private var investmentAndExitCard: some View {
        InvestmentStrategyCard(
            title: "Property Overview",
            propertyName: property?.name ?? "",
            overview: property?.description ?? " is a residential complex in a prime Dubai community.",
            tabs: investmentStrategyTabsData,
            onExpandMap: onViewMap
        ) {
            PropertyDetailMiniMapView(coordinate: propertyCard.coordinate)
        }
    }

    private var financialsCard: some View {
        VStack(alignment: .leading, spacing: 24) {
            FinancialsCard(
                tabs: financialsTabsData,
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
        InvestmentCalculatorView(
            titleText: "Calculator",
            initialInvestmentTitleText: "Initial Investment",
            holdingPeriodTitleText: "Holding Period",
            holdingPeriodMinLabel: "1 year",
            holdingPeriodMaxLabel: "5 years",
            holdingPeriodSuffix: "years",
            rentalReturnTitleText: "Net Rental Return (%)",
            rentalReturnValueText: formattedRentalReturn,
            valueGrowthTitleText: "Value Growth (%)",
            valueGrowthValueText: formattedValueGrowth,
            totalReturnTitleText: "Total Return",
            totalReturnValueText: formattedTotalReturnOnInvestment,
            disclaimerText: "Above figures are approximates and not guaranteed",
            initialInvestmentValue: $initialInvestment,
            holdingPeriodValue: $holdingPeriod,
            netRentalReturnPercent: $netRentalReturnPercent,
            valueGrowthPercent: $annualPropertyValueGrowthPercent,
            onInvestmentChanged: { _ in onCalculateReturns() },
            onHoldingPeriodChanged: { _ in onCalculateReturns() },
            onNetRentalReturnChanged: { _ in onCalculateReturns() },
            onValueGrowthChanged: { _ in onCalculateReturns() }
        )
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

    private var formattedRentalReturn: String {
        formatDecimal(rentalReturnAmount)
    }

    private var formattedValueGrowth: String {
        formatDecimal(valueGrowthAmount)
    }

    private var formattedTotalReturnOnInvestment: String {
        formatDecimal(totalReturnAmount)
    }

    private func formatDecimal(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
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
