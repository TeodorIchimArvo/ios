//
//  CurrencyText.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 26.01.2025.
//

import SwiftUI

/// A text component that displays currency amounts with the Dirham sign icon
/// The icon automatically aligns with the text font size
///
/// Usage:
/// ```swift
/// CurrencyText(value: 3000, font: .blinkerBold(size: 24))
///     .foregroundStyle(Color.darkGray)
///
/// CurrencyText(value: "3,000", font: .blinker(size: 16), color: .gray)
/// ```
public struct CurrencyText: View {
    // MARK: - Properties
    private let value: String
    private let font: Font
    private let fontSize: CGFloat
    private let color: Color?
    private let iconPosition: IconPosition
    private let spacing: CGFloat

    // MARK: - Icon Position
    public enum IconPosition {
        case leading
        case trailing
    }

    // MARK: - Initialization

    /// Creates a currency text with a numeric value
    /// - Parameters:
    ///   - value: The numeric value to display
    ///   - font: The font to use (e.g., .blinkerBold(size: 24))
    ///   - color: Optional text color
    ///   - iconPosition: Position of the dirham icon (default: .leading)
    ///   - spacing: Spacing between icon and text (default: 2)
    public init(
        value: Double,
        font: Font,
        fontSize: CGFloat,
        color: Color? = nil,
        iconPosition: IconPosition = .leading,
        spacing: CGFloat = 2
    ) {
        self.value = Self.formatNumber(value)
        self.font = font
        self.fontSize = fontSize
        self.color = color
        self.iconPosition = iconPosition
        self.spacing = spacing
    }

    /// Creates a currency text with a string value
    /// - Parameters:
    ///   - value: The string value to display
    ///   - font: The font to use (e.g., .blinkerBold(size: 24))
    ///   - color: Optional text color
    ///   - iconPosition: Position of the dirham icon (default: .leading)
    ///   - spacing: Spacing between icon and text (default: 2)
    public init(
        value: String,
        font: Font,
        fontSize: CGFloat,
        color: Color? = nil,
        iconPosition: IconPosition = .leading,
        spacing: CGFloat = 2
    ) {
        self.value = value
        self.font = font
        self.fontSize = fontSize
        self.color = color
        self.iconPosition = iconPosition
        self.spacing = spacing
    }

    /// Creates a currency text with an integer value
    /// - Parameters:
    ///   - value: The integer value to display
    ///   - font: The font to use (e.g., .blinkerBold(size: 24))
    ///   - color: Optional text color
    ///   - iconPosition: Position of the dirham icon (default: .leading)
    ///   - spacing: Spacing between icon and text (default: 2)
    public init(
        value: Int,
        font: Font,
        fontSize: CGFloat,
        color: Color? = nil,
        iconPosition: IconPosition = .leading,
        spacing: CGFloat = 2
    ) {
        self.value = Self.formatNumber(Double(value))
        self.font = font
        self.fontSize = fontSize
        self.color = color
        self.iconPosition = iconPosition
        self.spacing = spacing
    }

    // MARK: - Body
    public var body: some View {
        HStack(alignment: .center, spacing: spacing) {
            if iconPosition == .leading {
                dirhamIcon
            }

            Text(value)
                .font(font)

            if iconPosition == .trailing {
                dirhamIcon
            }
        }
        .foregroundStyle(color ?? Color.primary)
    }

    // MARK: - Views
    private var dirhamIcon: some View {
        Image.dirhamSign
            .renderingMode(.template)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: iconSize, height: iconSize)
    }

    // MARK: - Computed Properties

    /// Calculates the appropriate icon size based on the font size
    /// Icon is slightly smaller (85%) than the font size for better visual alignment
    private var iconSize: CGFloat {
        fontSize * 0.85
    }

    // MARK: - Helpers

    /// Formats a number with thousand separators (e.g., 100,000,000)
    private static func formatNumber(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.usesGroupingSeparator = true
        formatter.maximumFractionDigits = value.truncatingRemainder(dividingBy: 1) == 0 ? 0 : 2
        return formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
    }
}

// MARK: - Convenience Extensions
public extension CurrencyText {
    /// Creates currency text with Blinker Regular font
    static func regular(
        value: Double,
        size: CGFloat,
        color: Color? = nil,
        iconPosition: IconPosition = .leading
    ) -> CurrencyText {
        CurrencyText(
            value: value,
            font: .blinker(size: size),
            fontSize: size,
            color: color,
            iconPosition: iconPosition
        )
    }

    /// Creates currency text with Blinker Light font
    static func light(
        value: Double,
        size: CGFloat,
        color: Color? = nil,
        iconPosition: IconPosition = .leading
    ) -> CurrencyText {
        CurrencyText(
            value: value,
            font: .blinkerLight(size: size),
            fontSize: size,
            color: color,
            iconPosition: iconPosition
        )
    }

    /// Creates currency text with Blinker SemiBold font
    static func semiBold(
        value: Double,
        size: CGFloat,
        color: Color? = nil,
        iconPosition: IconPosition = .leading
    ) -> CurrencyText {
        CurrencyText(
            value: value,
            font: .blinkerSemiBold(size: size),
            fontSize: size,
            color: color,
            iconPosition: iconPosition
        )
    }

    /// Creates currency text with Blinker Bold font
    static func bold(
        value: Double,
        size: CGFloat,
        color: Color? = nil,
        iconPosition: IconPosition = .leading
    ) -> CurrencyText {
        CurrencyText(
            value: value,
            font: .blinkerBold(size: size),
            fontSize: size,
            color: color,
            iconPosition: iconPosition
        )
    }
}

// MARK: - Preview
#Preview("Currency Text Examples") {
    ScrollView {
        VStack(alignment: .leading, spacing: 24) {
            Text("Convenience Methods")
                .font(.blinkerBold(size: 18))

            CurrencyText.bold(value: 3000, size: 32, color: .darkGray)
            CurrencyText.semiBold(value: 1500.50, size: 24, color: .primaryOrange)
            CurrencyText.regular(value: 250, size: 16, color: .gray)
            CurrencyText.light(value: 99, size: 14, color: .secondaryGray)

            Divider()

            Text("Different Font Sizes")
                .font(.blinkerBold(size: 18))

            CurrencyText(
                value: 3000,
                font: .blinkerBold(size: 32),
                fontSize: 32,
                color: .darkGray
            )

            CurrencyText(
                value: 1500.50,
                font: .blinkerSemiBold(size: 24),
                fontSize: 24,
                color: .primaryOrange
            )

            CurrencyText(
                value: "250",
                font: .blinker(size: 16),
                fontSize: 16,
                color: .gray
            )

            CurrencyText(
                value: 99,
                font: .blinkerLight(size: 14),
                fontSize: 14,
                color: .secondaryGray
            )

            Divider()

            Text("Icon Position")
                .font(.blinkerBold(size: 18))

            CurrencyText.bold(value: 5000, size: 20, iconPosition: .leading)
            CurrencyText.bold(value: 5000, size: 20, iconPosition: .trailing)

            Divider()

            Text("Custom Spacing")
                .font(.blinkerBold(size: 18))

            CurrencyText(
                value: 2000,
                font: .blinker(size: 16),
                fontSize: 16,
                spacing: 0
            )

            CurrencyText(
                value: 2000,
                font: .blinker(size: 16),
                fontSize: 16,
                spacing: 4
            )

            CurrencyText(
                value: 2000,
                font: .blinker(size: 16),
                fontSize: 16,
                spacing: 8
            )

            Divider()

            Text("Real-World Examples")
                .font(.blinkerBold(size: 18))

            VStack(alignment: .leading, spacing: 12) {
                // Property price
                CurrencyText.bold(value: 1250000, size: 28, color: .darkGray)

                // Investment amount
                HStack {
                    Text("Investment:")
                        .font(.blinker(size: 14))
                        .foregroundStyle(Color.gray)
                    CurrencyText.semiBold(value: 50000, size: 14, color: .darkGray)
                }

                // Returns
                HStack {
                    Text("Expected Return:")
                        .font(.blinker(size: 14))
                        .foregroundStyle(Color.gray)
                    CurrencyText.semiBold(value: 7500, size: 14, color: .secondaryGreen4)
                }
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.secondaryGray.opacity(0.3), lineWidth: 1)
            )
        }
        .padding(20)
    }
}
