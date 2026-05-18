//
//  WalletApplePayButtonStyle.swift
//  DesignSystem
//

import SwiftUI

/// Black-on-white Apple Pay submit button used in the wallet's deposit
/// flow. Keeps a constant black background / white label regardless of
/// `\.isEnabled`, so the disabled state doesn't render as a low-contrast
/// gray washout. Taps are still blocked normally via `.disabled(…)`.
public struct WalletApplePayButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundColor(.white)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(Color.black)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}
