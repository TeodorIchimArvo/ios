//
//  StatusPill.swift
//  DesignSystem
//

import SwiftUI

/// Generic coloured rounded label used to render statuses across the app.
///
/// Distinct from `TransactionStatusBadge`, which is a wallet-specific
/// primitive-driven badge. `StatusPill` exposes visually-semantic styles plus
/// a `.custom` escape hatch so feature modules can render statuses without
/// re-deriving colour pairs in the app layer.
public struct StatusPill: View {

    // MARK: - Style

    /// Visual style of a `StatusPill`. Cases describe appearance, not domain
    /// meaning, so the same style can be reused across unrelated features.
    public enum Style: Sendable, Hashable {
        /// Amber treatment, for in-progress or attention-needed states.
        case warning
        /// Green treatment, for successful or completed states.
        case success
        /// Muted grey treatment, for inactive or reverted states.
        case neutral
        /// Blue treatment, for informational states.
        case info
        /// Caller-provided colour pair for one-off cases.
        case custom(background: Color, foreground: Color)
    }

    // MARK: - Properties

    private let text: String
    private let style: Style
    private let showsDot: Bool

    // MARK: - Initialization

    /// Creates a status pill.
    /// - Parameters:
    ///   - text: The label text.
    ///   - style: The visual style.
    ///   - showsDot: Whether a leading colour dot is rendered. Defaults to `true`.
    public init(text: String, style: Style, showsDot: Bool = true) {
        self.text = text
        self.style = style
        self.showsDot = showsDot
    }

    // MARK: - Body

    public var body: some View {
        HStack(spacing: 6) {
            if showsDot {
                Circle()
                    .fill(foregroundColor)
                    .frame(width: 6, height: 6)
            }
            Text(text)
                .font(.blinkerSemiBold(size: 12))
                .foregroundStyle(foregroundColor)
                .lineLimit(1)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Private

    private var backgroundColor: Color {
        switch style {
        case .warning:
            return .stateAwayLighter
        case .success:
            return .secondaryGreen5
        case .neutral:
            return .bgSurface800
        case .info:
            return .alertInformationBackground
        case .custom(let background, _):
            return background
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .warning:
            return .stateAwayDark
        case .success:
            return .guaranteedTextGreen
        case .neutral:
            return .textSub600
        case .info:
            return .stateInformationBase
        case .custom(_, let foreground):
            return foreground
        }
    }
}

// MARK: - Preview

#Preview("StatusPill") {
    let tiles: [(Color, String)] = [
        (.white, "Light"),
        (.black, "Dark")
    ]

    return VStack(spacing: 16) {
        ForEach(tiles, id: \.1) { tile in
            VStack(alignment: .leading, spacing: 12) {
                Text(tile.1)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(tile.0 == .white ? Color.textDarkGray : .white)

                HStack(spacing: 8) {
                    StatusPill(text: "Warning", style: .warning)
                    StatusPill(text: "Success", style: .success)
                    StatusPill(text: "Neutral", style: .neutral)
                }
                HStack(spacing: 8) {
                    StatusPill(text: "Info", style: .info)
                    StatusPill(
                        text: "Custom",
                        style: .custom(background: .tabBlue, foreground: .textDarkGray)
                    )
                }
                StatusPill(text: "No dot", style: .success, showsDot: false)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(tile.0)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }
    .padding()
    .background(Color.uiBackground)
}
