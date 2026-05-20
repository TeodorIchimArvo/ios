//
//  PrimaryFilledButtonStyle.swift
//  DesignSystem
//

import SwiftUI

/// Full-width primary button: `primaryOrange` fill, white label, 12pt corner
/// radius. Visual twin of `PrimaryButton(style: .primary)`.
///
/// Unlike `PrimaryButton`, this is a plain `ButtonStyle`, so it composes with
/// SwiftUI's `Button` and reliably fires its action inside sheets/drawers
/// (where `PrimaryButton`'s internal long-press gesture swallows taps).
public struct PrimaryFilledButtonStyle: ButtonStyle {
    private let cornerRadius: CGFloat = 12

    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.blinkerSemiBold(size: 16))
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color.primaryOrange.opacity(configuration.isPressed ? 0.8 : 1))
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

public extension ButtonStyle where Self == PrimaryFilledButtonStyle {
    /// Convenience accessor: `.buttonStyle(.primaryFilled)`.
    static var primaryFilled: PrimaryFilledButtonStyle { PrimaryFilledButtonStyle() }
}
