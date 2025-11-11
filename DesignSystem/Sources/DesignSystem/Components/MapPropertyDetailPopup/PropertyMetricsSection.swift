//
//  PropertyMetricsSection.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 09.11.2025.
//

import SwiftUI

/// Displays investment metrics in a two-column grid
struct PropertyMetricsSection: View {
    // MARK: - Properties

    private let rentalReturn: String
    private let priceGrowth: String

    // MARK: - Initialization

    init(rentalReturn: String, priceGrowth: String) {
        self.rentalReturn = rentalReturn
        self.priceGrowth = priceGrowth
    }

    // MARK: - Body

    var body: some View {
        HStack(spacing: 16) {
            metricItem(
                label: "Rental Return",
                value: rentalReturn,
                valueColor: .textDarkGray
            )

            metricItem(
                label: "Price Growth",
                value: priceGrowth,
                valueColor: .textDarkGray
            )
        }
    }

    // MARK: - Subviews

    private func metricItem(
        label: String,
        value: String,
        valueColor: Color
    ) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.blinker(size: 14))
                .foregroundColor(.textMediumGray)

            Text(value)
                .font(.blinkerSemiBold(size: 18))
                .foregroundColor(valueColor)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }

    // MARK: - Helpers

    private var isPositiveGrowth: Bool {
        priceGrowth.hasPrefix("+") || (!priceGrowth.hasPrefix("-") && !priceGrowth.contains("-"))
    }
}
