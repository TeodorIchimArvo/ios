//
//  PropertyPriceSection.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 09.11.2025.
//

import SwiftUI

/// Displays property price and view property button in a two-column layout
struct PropertyPriceSection: View {
    // MARK: - Properties

    private let price: Double
    private let onViewProperty: () -> Void
    private let showButton: Bool

    // MARK: - Initialization

    init(price: Double, onViewProperty: @escaping () -> Void, showButton: Bool = true) {
        self.price = price
        self.onViewProperty = onViewProperty
        self.showButton = showButton
    }

    // MARK: - Body

    var body: some View {
        HStack(alignment: .bottom, spacing: 12) {
            priceInfo
                .frame(alignment: .leading)
            if showButton {
                Spacer()
                viewPropertyButton
                    .frame(alignment: .trailing)
            }
        }
    }

    // MARK: - Subviews

    private var priceInfo: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Price")
                .font(.blinker(size: 14))
                .foregroundColor(.textMediumGray)

            Text("$\(formattedPrice)")
                .font(.blinkerSemiBold(size: 18))
                .foregroundColor(.textDarkGray)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Price: $\(formattedPrice)")
    }

    private var viewPropertyButton: some View {
        Button(action: onViewProperty) {
            Text("View Property")
                .font(.blinkerSemiBold(size: 16))
                .foregroundColor(.textDarkGray)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.textDarkGray, lineWidth: 1)
                )
        }
        .accessibilityLabel("View property details")
        .accessibilityHint("Double tap to view complete property information")
    }

    // MARK: - Helpers

    private var formattedPrice: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: price)) ?? "\(Int(price))"
    }
}
