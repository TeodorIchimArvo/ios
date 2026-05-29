//
//  CopyButton.swift
//  DesignSystem
//
//  An inline copy-to-clipboard icon button. Encapsulates the pasteboard +
//  haptic behind the UIKit availability guard so feature views stay free of
//  any UIKit import — they only need a value to copy.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// A bare `square.on.square` icon button that copies `value` to the system
/// pasteboard, fires a light haptic, and calls `onCopy` so the call site can
/// present a confirmation. Designed to sit inline next to a value label.
public struct CopyButton: View {

    // MARK: - Properties

    private let value: String
    private let size: CGFloat
    private let color: Color
    private let onCopy: ((String) -> Void)?

    // MARK: - Initialization

    /// Creates an inline copy button.
    /// - Parameters:
    ///   - value: The string copied to the pasteboard on tap.
    ///   - size: Icon point size. Defaults to 14.
    ///   - color: Icon tint. Defaults to `Color.textDarkBrownGray`.
    ///   - onCopy: Called with `value` after a successful copy.
    public init(
        value: String,
        size: CGFloat = 14,
        color: Color = Color.textDarkBrownGray,
        onCopy: ((String) -> Void)? = nil
    ) {
        self.value = value
        self.size = size
        self.color = color
        self.onCopy = onCopy
    }

    // MARK: - Body

    public var body: some View {
        Button(action: handleCopy) {
            Image(systemName: "square.on.square")
                .font(.system(size: size, weight: .medium))
                .foregroundColor(color)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Private

    private func handleCopy() {
        #if canImport(UIKit)
        UIPasteboard.general.string = value
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
        onCopy?(value)
    }
}
