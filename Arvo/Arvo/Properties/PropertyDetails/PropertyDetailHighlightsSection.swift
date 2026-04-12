//
//  PropertyDetailHighlightsSection.swift
//  Arvo
//
//  Created by Farid Shabonov on 21.02.2026.
//

import DesignSystem
import Networking
import SwiftUI

struct PropertyDetailHighlightsSection: View {
    let property: PropertyDetailsModel?
    var timeline: [PropertyTimeline] = []

    @State private var showDiscountSheet = false

    private var completedTimelineItems: [TimelineItem] {
        timeline
            .filter { $0.status == .completed }
            .map { item in
                let status: TimelineStatus
                switch item.status {
                case .completed: status = .done
                case .inProgress: status = .inProgress
                case .upcoming: status = .upcoming
                }
                return TimelineItem(
                    title: item.title,
                    date: item.date,
                    status: status,
                    ordinalSuffixProvider: Self.englishOrdinalSuffix
                )
            }
    }

    var body: some View {
        VStack(spacing: 12) {
            if !isFundedClosed {
                discountToValuationButton(discount: pricingDiscount)
            }

            if let rent = monthlyRent, rent > 0 {
                highlightCard(
                    icon: .coins,
                    title: "Current rent is \(formatCurrencyWithDirham(rent)) per month",
                    description: "Proceeds from Rent are distributed monthly to your wallet"
                )
            }

            if let netYield = netRentalYield, netYield > 0 {
                let grossYield = grossRentalYield ?? 0.0
                highlightCard(
                    icon: .chartLine,
                    title: "\(String(format: "%.2f", netYield))% Net Rental Return",
                    description: grossYield > 0
                        ? "With a Rental Return of \(String(format: "%.2f", grossYield))% without accounting for fees"
                        : "Net rental return after accounting for fees"
                )
            }

            if isFundedClosed, !completedTimelineItems.isEmpty {
                latestUpdatesSection
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
        )
        .sheet(isPresented: $showDiscountSheet) {
            DiscountToValuationSheetView(onDismiss: {
                showDiscountSheet = false
            })
            .presentationDetents([.fraction(0.7)])
            .presentationDragIndicator(.hidden)
        }
    }

    // MARK: - Latest Updates

    private var latestUpdatesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Latest Updates")
                .font(.blinkerSemiBold(size: 14))
                .foregroundStyle(Color.sand6)
                .padding(.vertical, 4)

            TimeLine(items: completedTimelineItems)

            Button {
                // TODO: Navigate to live updates
            } label: {
                Text("Live updates")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundStyle(Color.sand2)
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

    private static let englishOrdinalSuffix: (Int) -> String = { day in
        switch day {
        case 11, 12, 13:
            return "th"
        default:
            switch day % 10 {
            case 1: return "st"
            case 2: return "nd"
            case 3: return "rd"
            default: return "th"
            }
        }
    }

    // MARK: - Discount Button

    private func discountToValuationButton(discount: Double?) -> some View {
        Button {
            showDiscountSheet = true
        } label: {
            HStack(alignment: .center, spacing: 8) {
                Image.percent
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 24, height: 24)

                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 6) {
                        Text("Discount to Valuation  ")
                            .font(.blinkerSemiBold(size: 16))
                            .foregroundStyle(Color.textDarkBrownGray)

                        if let discount, discount > 0 {
                            Text("\(String(format: "%.0f", discount))% ")
                                .font(.blinkerSemiBold(size: 14))
                                .foregroundStyle(Color(hex: "5F8200"))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Color.mortar4)
                                .cornerRadius(4)
                        }

                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Color.textDarkBrownGray)
                    }

                    Text("We negotiated a below market purchase price")
                        .font(.blinker(size: 12))
                        .foregroundStyle(Color.textDarkBrownGray)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()
            }
            .padding(.horizontal, 8)
            .padding(.top, 4)
            .padding(.bottom, 8)
            .background(Color.cardBackgroundLight)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Data Helpers

    private var isFundedClosed: Bool {
        property?.fundingStatus.isFunded ?? false
    }

    private var pricingDiscount: Double? {
        // Use explicit discountToValuation if provided
        if let discount = property?.discountToValuation, discount > 0 {
            return discount
        }
        // Fall back to calculating from currentValuation vs price
        guard let property = property,
              property.currentValuation > 0,
              property.price > 0 else { return nil }
        let discount = ((property.currentValuation - property.price) / property.currentValuation) * 100.0
        return discount > 0 ? discount : nil
    }

    private var monthlyRent: Double? {
        guard let property = property,
              property.annualGrossYield > 0,
              property.price > 0 else { return nil }
        let monthly = (property.price * property.annualGrossYield) / 100.0 / 12.0
        return monthly > 0 ? monthly : nil
    }

    private var netRentalYield: Double? {
        guard let property = property else { return nil }
        if property.keyMetrics.netRoi > 0 { return property.keyMetrics.netRoi }
        return property.annualGrossYield > 0 ? property.annualGrossYield : nil
    }

    private var grossRentalYield: Double? {
        guard let property = property else { return nil }
        if property.keyMetrics.rentalYield > 0 { return property.keyMetrics.rentalYield }
        return property.annualGrossYield > 0 ? property.annualGrossYield : nil
    }

    // MARK: - View Builder

    private func highlightCard(icon: Image, title: String, description: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            icon
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 24, height: 24)

            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundStyle(Color.textDarkBrownGray)

                Text(description)
                    .font(.blinker(size: 12))
                    .foregroundStyle(Color.textDarkBrownGray)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()
        }
        .padding(.horizontal, 8)
    }

    // MARK: - Formatting

    private func formatCurrencyWithDirham(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        formatter.groupingSeparator = ","
        let formattedValue = formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
        return "AED \(formattedValue)"
    }
}
