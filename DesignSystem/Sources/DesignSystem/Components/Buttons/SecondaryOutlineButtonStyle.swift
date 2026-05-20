//
//  SecondaryOutlineButtonStyle.swift
//  DesignSystem
//

import SwiftUI

/// Full-width secondary button: white fill, `mortar3` (#BFBFBA) 1pt border,
/// 12pt corner radius, `textVeryDark` label.
///
/// Unlike `PrimaryButton`, this is a plain `ButtonStyle`, so it composes with
/// SwiftUI's `Button` and reliably fires its action inside sheets/drawers
/// (where `PrimaryButton`'s internal long-press gesture swallows taps).
public struct SecondaryOutlineButtonStyle: ButtonStyle {
    private let cornerRadius: CGFloat = 12

    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.blinkerSemiBold(size: 16))
            .foregroundStyle(Color.textVeryDark)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(configuration.isPressed ? Color.secondaryGray : Color.white)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.mortar3, lineWidth: 1)
            )
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

public extension ButtonStyle where Self == SecondaryOutlineButtonStyle {
    /// Convenience accessor: `.buttonStyle(.secondaryOutline)`.
    static var secondaryOutline: SecondaryOutlineButtonStyle { SecondaryOutlineButtonStyle() }
}
