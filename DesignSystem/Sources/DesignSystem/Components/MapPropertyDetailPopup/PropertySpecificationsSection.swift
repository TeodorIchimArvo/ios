//
//  PropertySpecificationsSection.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 09.11.2025.
//

import SwiftUI

/// Displays property specifications in a two-column grid
struct PropertySpecificationsSection: View {
    // MARK: - Properties

    private let bedrooms: Int
    private let bathrooms: Int
    private let area: String

    // MARK: - Initialization

    init(bedrooms: Int, bathrooms: Int, area: String) {
        self.bedrooms = bedrooms
        self.bathrooms = bathrooms
        self.area = area
    }

    // MARK: - Body

    var body: some View {
        HStack(spacing: 16) {
            specItem(
                label: "Bedrooms / Bathrooms",
                value: "\(bedrooms) | \(bathrooms)"
            )

            specItem(
                label: "Area",
                value: area
            )
        }
    }

    // MARK: - Subviews

    private func specItem(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.blinker(size: 14))
                .foregroundColor(.textMediumGray)

            Text(value)
                .font(.blinkerSemiBold(size: 18))
                .foregroundColor(.textDarkGray)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }
}
