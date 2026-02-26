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
    let timelineItems: [TimelineItem]

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            headerRow
            priceDisplay
            fundingProgressBar
            metricsSection
            timelineSection
        }
        .padding(16)
        .background(Color.cardBackgroundLight)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
        )
    }

    // MARK: - Header

    private var headerRow: some View {
        HStack {
            Text("Property Price")
                .font(.blinkerSemiBold(size: 14))
                .foregroundStyle(Color(.darkGray))

            Spacer()

            HStack(spacing: 4) {
                Image.sparkles
                    .font(.blinker(size: 12))
                Text("\(property?.viewsCount ?? 0) people viewed")
                    .font(.blinker(size: 12))
                    .foregroundStyle(Color.gray)
            }
        }
    }

    private var priceDisplay: some View {
        CurrencyText.semiBold(
            value: property?.price ?? 0,
            size: 30,
            color: .black
        )
        .multilineTextAlignment(.leading)
        .frame(alignment: .leading)
    }

    // MARK: - Funding Progress

    private var fundingProgressBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 8)

                    let progress = isFundedClosed ? 1.0 : fundingProgress
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.secondaryGreen2)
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

            if let fundedDate = property?.fundedDate {
                Text("Funded on \(fundedDate, formatter: dateFormatter)")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.darkGray)

                Image(systemName: "info.circle")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.darkGray)
            }
        }
    }

    @ViewBuilder
    private var fundingStatusText: some View {
        if isFundedClosed, let data = investmentData {
            if data.hasInvestments, let amount = data.userInvestmentAmount {
                Text("Your Investment: \(formatCurrency(amount, currency: "AED"))")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.darkGray)
            } else {
                Text("Fully Funded - View Other Properties")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.darkGray)
            }
        } else {
            Text("\(Int(fundingProgress * 100))% funded")
                .font(.blinkerSemiBold(size: 14))
                .foregroundStyle(Color.darkGray)
        }
    }

    // MARK: - Metrics

    @ViewBuilder
    private var metricsSection: some View {
        if isFundedClosed {
            fundedClosedMetrics
        } else {
            defaultMetrics
        }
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
            infoRow(title: "Net Rental Return", value: "\(String(format: "%.2f", netRentalReturn))%")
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

    private var defaultMetrics: some View {
        VStack(spacing: 16) {
            infoRow(
                title: "Investors",
                value: "\(property?.fundingStatus.totalInvestors ?? property?.fundingStatus.currentInvestors ?? 0)"
            )

            HStack {
                Text("Average Investment")
                    .font(.blinker(size: 14))
                    .foregroundStyle(Color.darkGray)

                Spacer()

                CurrencyText.semiBold(
                    value: property?.averageInvestment ?? 0,
                    size: 18
                )
            }

            infoRow(
                title: "Est. Net Yield",
                value: "\(String(format: "%.2f", property?.annualGrossYield ?? 0))%"
            )

            infoRow(
                title: "Est. Capital Appreciation",
                value: "\(String(format: "%.2f", property?.estimatedCapitalAppreciation ?? 0))%"
            )

            infoRow(title: "Est. 5 Year Return", value: "48.51%")
        }
    }

    // MARK: - Timeline

    private var timelineSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Timeline")
                .font(.blinkerSemiBold(size: 18))
                .foregroundStyle(Color.darkGray)

            TimeLine(items: timelineItems)
        }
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
