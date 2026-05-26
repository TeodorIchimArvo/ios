//
//  PropertyDetailPriceSection.swift
//  Arvo
//
//  Created by Farid Shabonov on 21.02.2026.
//

import DesignSystem
import Networking
import SwiftUI

struct PropertyDetailPriceSection: View {
    let property: PropertyDetailsModel?
    let investmentData: PropertyInvestmentResponse?
    let isLoadingInvestment: Bool
    let isFundedClosed: Bool
    let fundingProgress: Double
    let investors: [PropertyInvestor]
    @Binding var initialInvestment: Double
    let onOpenCalculator: () -> Void
    let onAddToCart: () -> Void
    let onGoToPortfolio: () -> Void

    @State private var activeInfoDrawer: InfoDrawerContent?
    @State private var showDiscountSheet = false

    private static let availableAmountDrawer = InfoDrawerContent(
        title: "Available Amount",
        body: "The remaining amount needed to fully fund this property. This includes the property price as well as transaction costs and fees such as the title deed transfer fee, trustee costs, and Arvo fees. The full breakdown can be seen in the Financials or in the Projections document."
    )
    @FocusState private var isInvestmentFieldFocused: Bool

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter
    }()

    private let avatarPlaceholderColors: [Color] = [
        .secondaryOrange4,
        .secondaryYellow4,
        .secondaryGreen5,
        .secondaryBlue4,
    ]

    var body: some View {
        Group {
            if isFundedClosed, let data = investmentData, data.hasInvestments {
                fundedInvestedCard(data: data)
            } else {
                defaultCard
            }
        }
        .infoDrawer($activeInfoDrawer)
        .sheet(isPresented: $showDiscountSheet) {
            DiscountToValuationSheetView(onDismiss: {
                showDiscountSheet = false
            })
            .presentationDetents([.fraction(0.7)])
            .presentationDragIndicator(.hidden)
        }
    }

    // MARK: - Default Card

    private var defaultCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            headerRow
            priceDisplay
            fundingProgressBar
            metricsSection
            if !isFundedClosed {
                investmentActionsSection
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
        )
    }

    // MARK: - Funded Invested Card

    private func fundedInvestedCard(data: PropertyInvestmentResponse) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 16) {
                headerRow
                priceDisplay
                fundingProgressBar
            }
            .padding(.horizontal, 12)

            fundedMetricsCard
                .padding(.horizontal, 12)

            investorsSection
                .padding(.horizontal, 12)

            investmentBanner(data: data)

            investmentBreakdown(data: data)
                .padding(.horizontal, 12)
        }
        .padding(.vertical, 12)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
        )
    }

    private var fundedMetricsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                metricColumn(
                    value: "\(String(format: "%.2f", property?.annualGrossYield ?? 0))%",
                    label: "Expected Net Rental Yield",
                    alignment: .leading
                )

                metricColumn(
                    value: "\(String(format: "%.2f", property?.estimatedCapitalAppreciation ?? 0))%",
                    label: "Value Growth",
                    alignment: .center
                )

                VStack(alignment: .trailing, spacing: 0) {
                    CurrencyText.semiBold(
                        value: property?.currentValuation ?? 0,
                        size: 18
                    )
                    Text("Current Valuation")
                        .font(.blinker(size: 12))
                        .foregroundStyle(Color.textVeryDarkGray)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
            }

            Text("Above return values are approximates")
                .font(.blinker(size: 12))
                .foregroundStyle(Color.textDarkBrownGray)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 12)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(Color.cardFillMedium)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.cardOutlineBright, lineWidth: 1)
        )
    }

    private func investmentBanner(data: PropertyInvestmentResponse) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 0) {
                Text("Your Investment Value")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.statusSuccessGreenAlt)

                CurrencyText.semiBold(
                    value: data.userInvestmentAmount ?? 0,
                    size: 20
                )
            }

            Spacer()

            Button(action: onGoToPortfolio) {
                Text("Go To Portfolio")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundStyle(Color.textVeryDarkGray)
                    .padding(.horizontal, 16)
                    .frame(height: 36)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.secondaryGreen5)
    }

    private func investmentBreakdown(data: PropertyInvestmentResponse) -> some View {
        VStack(spacing: 16) {
            VStack(spacing: 2) {
                currencyInfoRow(title: "Rent Earned Total", value: data.totalRentEarned)
                if let share = data.yourShare {
                    currencyInfoRow(title: "Your Share", value: share.rentEarned)
                }
            }

            VStack(spacing: 2) {
                currencyInfoRow(title: "Total Value Growth", value: data.totalValueGrowth)
                if let share = data.yourShare {
                    currencyInfoRow(title: "Your Share", value: share.valueGrowth)
                }
            }
        }
    }

    private func currencyInfoRow(title: String, value: Double) -> some View {
        HStack {
            Text(title)
                .font(.blinker(size: 14))
                .foregroundStyle(Color.outline1)

            Spacer()

            CurrencyText.semiBold(value: value, size: 18)
        }
    }

    // MARK: - Header

    private var headerRow: some View {
        HStack {
            Text("Property Price")
                .font(.blinkerSemiBold(size: 14))
                .foregroundStyle(Color.sand5)

            Spacer()
        }
    }

    private var priceDisplay: some View {
        HStack(alignment: .center, spacing: 2) {
            CurrencyText.semiBold(
                value: property?.price ?? 0,
                size: 30,
                color: .black
            )

            Button(action: { showDiscountSheet = true }) {
                Image.shieldCheck
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 20, height: 20)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Funding Progress

    private var fundingProgressBar: some View {
        VStack(alignment: .leading, spacing: 10) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.secondaryGreen4)
                        .frame(height: 8)

                    let progress = isFundedClosed ? 1.0 : fundingProgress
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.primaryGreen)
                        .frame(width: geometry.size.width * progress, height: 8)
                }
            }
            .frame(height: 8)

            fundingStatusRow
        }
    }

    private var fundingStatusRow: some View {
        HStack {
            fundingStatusText

            Spacer()

            if isFundedClosed {
                if let fundedDate = property?.fundedDate {
                    HStack(spacing: 4) {
                        Text("Funded on \(fundedDate, formatter: dateFormatter)")
                            .font(.blinkerSemiBold(size: 14))
                            .foregroundStyle(Color.sand5)

                        Button(action: { activeInfoDrawer = Self.availableAmountDrawer }) {
                            Image(systemName: "info.circle")
                                .font(.system(size: 14))
                                .foregroundStyle(Color.sand5)
                        }
                        .buttonStyle(.plain)
                    }
                }
            } else {
                availableAmountLabel
            }
        }
    }

    private var availableAmountLabel: some View {
        HStack(spacing: 4) {
            let availableAmount = (property?.price ?? 0) * (1.0 - fundingProgress)
            CurrencyText.semiBold(
                value: availableAmount,
                size: 14,
                color: .sand5
            )

            Text("available")
                .font(.blinkerSemiBold(size: 14))
                .foregroundStyle(Color.sand5)

            Button(action: { activeInfoDrawer = Self.availableAmountDrawer }) {
                Image(systemName: "info.circle")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.sand5)
            }
            .buttonStyle(.plain)
        }
    }

    @ViewBuilder
    private var fundingStatusText: some View {
        if isFundedClosed, let data = investmentData {
            if data.hasInvestments {
                Text("100% funded")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.sand5)
            } else {
                Text("Fully Funded - View Other Properties")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.sand5)
            }
        } else {
            Text("\(Int(fundingProgress * 100))% funded")
                .font(.blinkerSemiBold(size: 14))
                .foregroundStyle(Color.sand5)
        }
    }

    // MARK: - Metrics

    @ViewBuilder
    private var metricsSection: some View {
        if isFundedClosed {
            fundedClosedMetrics
        } else {
            returnMetricsCard
        }
    }

    private var returnMetricsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                metricColumn(
                    value: "\(String(format: "%.2f", property?.annualGrossYield ?? 0))%",
                    label: "Exp. Net Rental Yield",
                    alignment: .leading
                )

                metricColumn(
                    value: "\(String(format: "%.2f", property?.estimatedCapitalAppreciation ?? 0))%",
                    label: "Value Growth",
                    alignment: .center
                )

                metricColumn(
                    value: "48.51%",
                    label: "5 Year Return",
                    alignment: .trailing
                )
            }

            Text("Above return values are approximates")
                .font(.blinker(size: 12))
                .foregroundStyle(Color.textDarkBrownGray)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 12)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(Color.cardFillMedium)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.cardOutlineBright, lineWidth: 1)
        )
    }

    private func metricColumn(
        value: String,
        label: String,
        alignment: HorizontalAlignment
    ) -> some View {
        VStack(alignment: alignment, spacing: 0) {
            Text(value)
                .font(.blinkerSemiBold(size: 18))
                .foregroundStyle(Color.textVeryDarkGray)

            Text(label)
                .font(.blinker(size: 12))
                .foregroundStyle(Color.textVeryDarkGray)
                .lineLimit(1)
        }
        .frame(
            maxWidth: .infinity,
            alignment: Alignment(horizontal: alignment, vertical: .center)
        )
    }

    @ViewBuilder
    private var fundedClosedMetrics: some View {
        if isLoadingInvestment {
            HStack {
                Spacer()
                ProgressView()
                    .padding(.vertical, 20)
                Spacer()
            }
        } else if let data = investmentData {
            VStack(spacing: 16) {
                if data.hasInvestments {
                    userInvestmentMetrics(data: data)
                } else {
                    propertyTotalMetrics(data: data)
                }
            }
        }
    }

    @ViewBuilder
    private func userInvestmentMetrics(data: PropertyInvestmentResponse) -> some View {
        #if os(iOS)
        if let rentEarnedTotal = data.rentEarnedTotal {
            infoRow(title: "Rent Earned Total", value: formatCurrency(rentEarnedTotal, currency: "AED"))
        }
        #else
        if let netRentalReturn = data.netRentalReturn {
            infoRow(title: "Expected Net Rental Yield", value: "\(String(format: "%.2f", netRentalReturn))%")
        }
        #endif

        infoRow(title: "Total Value Growth", value: formatCurrency(data.totalValueGrowth, currency: "AED"))

        if let share = data.yourShare {
            infoRow(title: "Your Rent Earned", value: formatCurrency(share.rentEarned, currency: "AED"))
            infoRow(title: "Your Value Growth", value: formatCurrency(share.valueGrowth, currency: "AED"))

            if let netReturn = share.netRentalReturn {
                infoRow(title: "Your Net Return", value: "\(String(format: "%.2f", netReturn))%")
            }
        }
    }

    @ViewBuilder
    private func propertyTotalMetrics(data: PropertyInvestmentResponse) -> some View {
        infoRow(title: "Total Rent Earned", value: formatCurrency(data.totalRentEarned, currency: "AED"))
        infoRow(title: "Total Value Growth", value: formatCurrency(data.totalValueGrowth, currency: "AED"))
    }

    // MARK: - Investment Actions

    private var investmentActionsSection: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                calculatorButton
                investmentTextField
            }
            addToCartButton
            investorsSection
        }
    }

    private var calculatorButton: some View {
        Button(action: onOpenCalculator) {
            Image.calculator
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 20, height: 20)
                .foregroundStyle(Color.darkGray)
                .frame(width: 44, height: 44)
                .background(Color.cardFillMedium)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    private var investmentTextField: some View {
        HStack(spacing: 4) {
            Image.dirhamSign
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 16, height: 16)
                .foregroundStyle(Color.sand5)

            TextField(
                "",
                text: Binding(
                    get: {
                        if isInvestmentFieldFocused {
                            return String(format: "%.0f", initialInvestment)
                        }
                        let formatter = NumberFormatter()
                        formatter.numberStyle = .decimal
                        formatter.maximumFractionDigits = 0
                        return formatter.string(from: NSNumber(value: initialInvestment)) ?? ""
                    },
                    set: { newValue in
                        let digits = newValue.filter { "0123456789".contains($0) }
                        if digits.isEmpty {
                            initialInvestment = 0
                        } else if let value = Double(digits) {
                            initialInvestment = max(0, min(value, 100_000_000))
                        }
                    }
                )
            )
            .keyboardType(.numberPad)
            .focused($isInvestmentFieldFocused)
            .font(.blinkerSemiBold(size: 16))
            .foregroundStyle(Color.sand5)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 8)
        .padding(.vertical, 10)
        .background(Color.cardBackgroundLight)
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(
                    isInvestmentFieldFocused ? Color.primaryOrange : Color.outline1.opacity(0.4),
                    lineWidth: isInvestmentFieldFocused ? 2 : 1
                )
        )
        .animation(.easeInOut(duration: 0.2), value: isInvestmentFieldFocused)
    }

    private var addToCartButton: some View {
        Button(action: onAddToCart) {
            HStack(spacing: 6) {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .semibold))
                Text("Add To Cart")
                    .font(.blinkerSemiBold(size: 16))
            }
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background(Color.primaryOrange)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Investors Section

    @ViewBuilder
    private var investorsSection: some View {
        let totalInvestors = property?.fundingStatus.totalInvestors
            ?? property?.fundingStatus.currentInvestors
            ?? 0

        if totalInvestors > 0 {
            HStack(spacing: 2) {
                investorAvatarGroup(totalCount: totalInvestors)

                Text("users have already invested")
                    .font(.blinker(size: 14))
                    .foregroundStyle(Color.textVeryDarkGray)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func investorAvatarGroup(totalCount: Int) -> some View {
        HStack(spacing: -4) {
            let visibleInvestors = Array(investors.prefix(4))
            ForEach(Array(visibleInvestors.enumerated()), id: \.element.id) { index, investor in
                investorAvatar(
                    investor: investor,
                    placeholderColor: avatarPlaceholderColors[index % avatarPlaceholderColors.count]
                )
            }

            let remainingCount = totalCount - visibleInvestors.count
            if remainingCount > 0 {
                Text("\(remainingCount)")
                    .font(.blinkerSemiBold(size: 12))
                    .foregroundStyle(Color.textVeryDarkGray)
                    .frame(width: 20, height: 20)
                    .background(Color.uiBackground)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(Color.white, lineWidth: 2)
                    )
            }
        }
        .padding(.trailing, 4)
    }

    private func investorAvatar(
        investor: PropertyInvestor,
        placeholderColor: Color
    ) -> some View {
        Group {
            if let avatarURL = investor.avatarURL, let url = URL(string: avatarURL) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Circle()
                        .fill(placeholderColor)
                }
            } else {
                Circle()
                    .fill(placeholderColor)
            }
        }
        .frame(width: 20, height: 20)
        .clipShape(Circle())
        .overlay(
            Circle()
                .stroke(Color.white, lineWidth: 2)
        )
    }

    // MARK: - Helpers

    private func infoRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.blinker(size: 14))
                .foregroundStyle(Color.outline1)

            Spacer()

            Text(value)
                .font(.blinkerSemiBold(size: 18))
                .foregroundStyle(Color.textVeryDarkGray)
        }
    }

    private func formatCurrency(_ value: Double, currency: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "\(currency) \(value)"
    }
}
