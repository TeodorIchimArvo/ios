//
//  ViewedStatusView.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 09.11.2025.
//

import SwiftUI

/// A badge indicating that a property has been viewed by the user
/// Displays an orange eye icon and "Viewed" text on a white rounded rectangle background
public struct ViewedStatusView: View {
    // MARK: - Design Constants

    private let cornerRadius: CGFloat = 4
    private let iconSize: CGFloat = 12
    private let fontSize: CGFloat = 12
    private let horizontalPadding: CGFloat = 8
    private let verticalPadding: CGFloat = 4
    private let spacing: CGFloat = 4
    private let shadowRadius: CGFloat = 2
    private let shadowOpacity: CGFloat = 0.1
    private let shadowY: CGFloat = 1

    // MARK: - Body

    public var body: some View {
        HStack(spacing: spacing) {
            // Orange eye icon
            Image(systemName: "eye.fill")
                .foregroundColor(Color(.primaryOrange))
                .font(.system(size: iconSize))

            // "Viewed" text
            Text("Viewed")
                .font(.blinker(size: fontSize))
                .foregroundColor(.textDarkGray)
        }
        .padding(.vertical, verticalPadding)
        .padding(.horizontal, horizontalPadding)
        .background(
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(Color.white)
                .shadow(
                    color: Color.black.opacity(shadowOpacity),
                    radius: shadowRadius,
                    x: 0,
                    y: shadowY
                )
        )
    }
}

// MARK: - Preview Provider

#Preview("Viewed Badge") {
    ZStack {
        Color.gray.opacity(0.1)
            .ignoresSafeArea()

        VStack(spacing: 40) {
            ViewedStatusView()

            ViewedStatusView()
                .scaleEffect(1.5)
        }
    }
}
