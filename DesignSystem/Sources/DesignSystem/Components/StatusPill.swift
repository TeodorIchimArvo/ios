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
    private let dotColorOverride: Color?

    // MARK: - Initialization

    /// Creates a status pill.
    /// - Parameters:
    ///   - text: The label text.
    ///   - style: The visual style.
    ///   - showsDot: Whether a leading colour dot is rendered. Defaults to `true`.
    ///   - dotColor: Overrides the leading dot's colour while keeping the
    ///     style's background and text colours. Used by the funding pills,
    ///     which are neutral white chips with a state-coloured dot. Defaults
    ///     to `nil` (dot matches the text colour).
    public init(
        text: String,
        style: Style,
        showsDot: Bool = true,
        dotColor: Color? = nil
    ) {
        self.text = text
        self.style = style
        self.showsDot = showsDot
        self.dotColorOverride = dotColor
    }

    // MARK: - Body

    public var body: some View {
        // Matches Figma "Status Badge [1.1]": radius 8, asymmetric padding
        // (leading 6 / trailing 8 / vertical 4), 6pt dot, gap 4. Neutral is a
        // white chip with a hairline border (not a grey fill).
        HStack(spacing: 4) {
            if showsDot {
                Circle()
                    .fill(dotColorOverride ?? dotColor)
                    .frame(width: 6, height: 6)
            }
            Text(text)
                .font(.blinkerSemiBold(size: 12))
                .foregroundStyle(foregroundColor)
                .lineLimit(1)
        }
        .padding(.leading, 6)
        .padding(.trailing, 8)
        .padding(.vertical, 4)
        .background(backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(borderColor, lineWidth: 1)
        }
    }

    // MARK: - Private

    private var backgroundColor: Color {
        switch style {
        case .warning:
            return .stateAwayLighter
        case .success:
            return .secondaryGreen5
        case .neutral:
            return .white
        case .info:
            return .alertInformationBackground
        case .custom(let background, _):
            return background
        }
    }

    /// Hairline border — only the neutral (white) chip carries one.
    private var borderColor: Color {
        switch style {
        case .neutral:
            return .strokeSoft100
        default:
            return .clear
        }
    }

    /// Dot colour when no override is supplied. Filled styles use the
    /// saturated state "base" colour for the dot while the text uses the
    /// darker shade; for `away`/warning this is `#F6B51E`. Other styles keep
    /// the dot in their text colour.
    private var dotColor: Color {
        switch style {
        case .warning:
            return .stateAwayBase
        default:
            return foregroundColor
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .warning:
            return .stateAwayDark
        case .success:
            return .successDark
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
