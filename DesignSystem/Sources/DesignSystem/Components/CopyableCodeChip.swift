//
//  CopyableCodeChip.swift
//  DesignSystem
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Read-only field that displays a short code with a trailing copy button.
/// On tap, copies to the system pasteboard, fires a light haptic, and calls
/// `onCopy` so the call site can present a localized confirmation toast.
public struct CopyableCodeChip: View {

    // MARK: - Properties

    private let code: String
    private let placeholder: String?
    private let onCopy: ((String) -> Void)?

    // MARK: - Initialization

    /// Creates a copyable code chip.
    /// - Parameters:
    ///   - code: The code to display and copy. When empty, `placeholder` shows.
    ///   - placeholder: Text shown when `code` is empty. Copy is disabled.
    ///   - onCopy: Called with the copied code after a successful copy.
    public init(
        code: String,
        placeholder: String? = nil,
        onCopy: ((String) -> Void)? = nil
    ) {
        self.code = code
        self.placeholder = placeholder
        self.onCopy = onCopy
    }

    // MARK: - Body

    public var body: some View {
        HStack(spacing: 8) {
            Text(displayText)
                .font(.blinkerSemiBold(size: 15))
                .foregroundStyle(isShowingPlaceholder ? Color.placeholderBrown : Color.textDarkGray)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button(action: handleCopy) {
                Image(systemName: "doc.on.doc")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(isCopyEnabled ? Color.textDarkGray : Color.textMediumGray)
                    .frame(width: 32, height: 32)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(!isCopyEnabled)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.borderLightGray, lineWidth: 1)
        )
    }

    // MARK: - Private

    private var isShowingPlaceholder: Bool {
        code.isEmpty && placeholder != nil
    }

    private var isCopyEnabled: Bool {
        !code.isEmpty
    }

    private var displayText: String {
        if code.isEmpty, let placeholder {
            return placeholder
        }
        return code
    }

    private func handleCopy() {
        guard isCopyEnabled else { return }
        #if canImport(UIKit)
        UIPasteboard.general.string = code
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
        onCopy?(code)
    }
}

// MARK: - Preview

#Preview("CopyableCodeChip") {
    VStack(spacing: 16) {
        VStack(alignment: .leading, spacing: 12) {
            Text("Light")
                .font(.blinkerSemiBold(size: 13))
                .foregroundStyle(Color.textDarkGray)
            CopyableCodeChip(code: "ARVO-7F3K")
            CopyableCodeChip(code: "", placeholder: "Generating…")
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))

        VStack(alignment: .leading, spacing: 12) {
            Text("Dark")
                .font(.blinkerSemiBold(size: 13))
                .foregroundStyle(.white)
            CopyableCodeChip(code: "ARVO-7F3K")
            CopyableCodeChip(code: "", placeholder: "Generating…")
        }
        .padding(16)
        .background(Color.black)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    .padding()
    .background(Color.uiBackground)
}
