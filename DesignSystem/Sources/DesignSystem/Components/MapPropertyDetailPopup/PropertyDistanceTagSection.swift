//
//  PropertyDistanceTagSection.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 09.11.2025.
//

import SwiftUI

/// Displays property distance as a centered pill tag
struct PropertyDistanceTagSection: View {
    // MARK: - Properties

    private let distance: String

    // MARK: - Design Constants

    private let tagPadding: CGFloat = 6
    private let tagCornerRadius: CGFloat = 12
    private let iconSize: CGFloat = 12
    private let tagSpacing: CGFloat = 4

    // MARK: - Initialization

    init(distance: String) {
        self.distance = distance
    }

    // MARK: - Body

    var body: some View {
        HStack(spacing: tagSpacing) {
            Image(systemName: "mappin.fill")
                .font(.system(size: iconSize))
                .foregroundColor(.textDarkGray)

            Text(distance)
                .font(.blinker(size: 12))
                .foregroundColor(.textDarkGray)
        }
        .padding(.horizontal, tagPadding)
        .padding(.vertical, 4)
        .background(Color.tagBackgroundGray)
        .cornerRadius(tagCornerRadius)
    }
}
