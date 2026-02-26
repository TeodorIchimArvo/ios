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

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter
    }()

    var body: some View {
        VStack(spacing: 16) {
            if let discount = pricingDiscount, discount > 0 {
                highlightCard(
                    icon: .coupons,
                    title: "Well priced",
                    description: "This property offers a \(String(format: "%.0f", discount))% discount compared to its valuation"
                )
            }

            if let rent = monthlyRent, rent > 0 {
                highlightCard(
                    icon: .coins,
                    title: "Current rent is \(formatCurrency(rent, currency: "AED")) per month",
                    description: "Rent is distributed monthly to your wallet, after standard charges and fees"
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

            highlightCard(
                icon: .noticeCircled,
                title: "Informational",
                description: informationalDescription
            )
        }
        .padding(16)
        .background(Color.cardBackgroundLight)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
        )
    }

    // MARK: - Data Helpers

    private var informationalDescription: String {
        if let fundedDate = property?.fundedDate {
            return "All information on this page is from \(dateFormatter.string(from: fundedDate)), the date that the property closed funding."
        }
        return "All information on this page is from the date that the property closed funding."
    }

    private var pricingDiscount: Double? {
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
        HStack(alignment: .top, spacing: 12) {
            icon
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 30, height: 30)

            VStack(alignment: .leading, spacing: 4) {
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
    }

    private func formatCurrency(_ value: Double, currency: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "\(currency) \(value)"
    }
}
