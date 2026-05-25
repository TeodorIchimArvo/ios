//
//  TransactionStatusBadge.swift
//  DesignSystem
//

import SwiftUI

/// Compact status pill used on wallet transaction rows. The app layer
/// computes the colours and label for each status and passes only concrete
/// primitives in — this component has no knowledge of transaction states.
public struct TransactionStatusBadge: View {
    private let text: String
    private let backgroundColor: Color
    private let textColor: Color
    private let dotColor: Color
    private let showsBorder: Bool
    private let borderColor: Color

    /// Creates a status badge.
    /// - Parameters:
    ///   - text: The status label to display.
    ///   - backgroundColor: Fill colour behind the pill.
    ///   - textColor: Colour of the label text.
    ///   - dotColor: Colour of the leading status dot.
    ///   - showsBorder: When `true`, draws a 1pt border using `borderColor`.
    ///   - borderColor: Border colour, applied only when `showsBorder` is `true`.
    public init(
        text: String,
        backgroundColor: Color,
        textColor: Color,
        dotColor: Color,
        showsBorder: Bool = false,
        borderColor: Color = .clear
    ) {
        self.text = text
        self.backgroundColor = backgroundColor
        self.textColor = textColor
        self.dotColor = dotColor
        self.showsBorder = showsBorder
        self.borderColor = borderColor
    }

    public var body: some View {
        HStack(spacing: 2) {
            statusDot
            Text(text)
                .font(.blinkerSemiBold(size: 12))
                .foregroundColor(textColor)
                .lineLimit(1)
        }
        .padding(.leading, 4)
        .padding(.trailing, 8)
        .padding(.vertical, 4)
        .background(backgroundColor)
        .cornerRadius(8)
        .overlay(borderOverlay)
    }

    // MARK: - Private Views

    private var statusDot: some View {
        Circle()
            .fill(dotColor)
            .frame(width: 6, height: 6)
            .frame(width: 16, height: 16)
    }

    @ViewBuilder
    private var borderOverlay: some View {
        if showsBorder {
            RoundedRectangle(cornerRadius: 8)
                .stroke(borderColor, lineWidth: 1)
        }
    }
}
