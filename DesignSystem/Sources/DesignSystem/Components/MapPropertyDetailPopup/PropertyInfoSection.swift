//
//  PropertyInfoSection.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 09.11.2025.
//

import SwiftUI

/// Displays property title
struct PropertyInfoSection: View {
    // MARK: - Properties

    private let title: String

    // MARK: - Initialization

    init(title: String) {
        self.title = title
    }

    // MARK: - Body

    var body: some View {
        Text(title)
            .font(.blinkerBold(size: 18))
            .foregroundColor(.textDarkGray)
            .lineLimit(2)
            .truncationMode(.tail)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
            .accessibilityLabel("Property title: \(title)")
    }
}
