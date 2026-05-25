//
//  WalletTransactionCard.swift
//  DesignSystem
//

import SwiftUI

/// A single transaction row card in the wallet. All status-dependent values
/// (icon, colours, labels, badge) are resolved by the app layer and passed
/// in as concrete primitives — this component carries no domain knowledge.
public struct WalletTransactionCard: View {
    private let iconChipBackground: Color
    private let iconImage: Image
    private let iconGlyphColor: Color
    private let title: String
    private let extraCountText: String?
    private let amount: Double
    private let dateText: String
    private let badge: TransactionStatusBadge

    /// Creates a transaction card.
    /// - Parameters:
    ///   - iconChipBackground: Fill colour of the 24x24 icon chip.
    ///   - iconImage: Glyph rendered (as a template) inside the chip.
    ///   - iconGlyphColor: Tint applied to `iconImage`.
    ///   - title: Primary transaction title.
    ///   - extraCountText: Optional grey count pill shown after the title.
    ///   - amount: Transaction amount, rendered with the dirham glyph.
    ///   - dateText: Pre-formatted date string.
    ///   - badge: The status badge shown on the bottom row.
    public init(
        iconChipBackground: Color,
        iconImage: Image,
        iconGlyphColor: Color,
        title: String,
        extraCountText: String? = nil,
        amount: Double,
        dateText: String,
        badge: TransactionStatusBadge
    ) {
        self.iconChipBackground = iconChipBackground
        self.iconImage = iconImage
        self.iconGlyphColor = iconGlyphColor
        self.title = title
        self.extraCountText = extraCountText
        self.amount = amount
        self.dateText = dateText
        self.badge = badge
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            topRow
            bottomRow
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color(red: 10 / 255, green: 13 / 255, blue: 20 / 255).opacity(0.03), radius: 1, x: 0, y: 1)
    }

    // MARK: - Private Views

    private var iconChip: some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(iconChipBackground)
            .frame(width: 24, height: 24)
            .overlay(glyph)
    }

    private var glyph: some View {
        iconImage
            .renderingMode(.template)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: 12, height: 12)
            .foregroundColor(iconGlyphColor)
    }

    @ViewBuilder
    private var extraCountPill: some View {
        if let extraCountText {
            Text(extraCountText)
                .font(.blinker(size: 12))
                .foregroundColor(Color.stateFadedDark)
                .padding(.horizontal, 2)
                .frame(minWidth: 20)
                .background(Color.bgSurface800)
                .clipShape(Capsule())
        }
    }

    private var topRow: some View {
        HStack(spacing: 8) {
            HStack(spacing: 8) {
                iconChip
                Text(title)
                    .font(.blinkerSemiBold(size: 18))
                    .foregroundColor(Color.textVeryDarkGray)
                    .lineLimit(1)
                extraCountPill
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            CurrencyText.semiBold(value: amount, size: 18, color: Color.textVeryDarkGray)
        }
        .padding(.trailing, 8)
    }

    private var bottomRow: some View {
        HStack(spacing: 8) {
            Text(dateText)
                .font(.blinker(size: 14))
                .foregroundColor(Color.textSoft300)
                .frame(maxWidth: .infinity, alignment: .leading)
            badge
        }
        .frame(height: 24)
    }
}
