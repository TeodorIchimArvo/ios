//
//  Checkbox.swift
//  DesignSystem
//

import SwiftUI

/// 24×24 rounded checkbox with optional trailing label. Tapping anywhere on
/// the box+label hit area toggles the binding. Checked state uses the
/// brand orange fill with a white checkmark; unchecked is white with a
/// `Color.sand7` border.
public struct Checkbox: View {
    @Binding private var isChecked: Bool
    private let label: String?

    public init(isChecked: Binding<Bool>, label: String? = nil) {
        self._isChecked = isChecked
        self.label = label
    }

    public var body: some View {
        Button(action: { isChecked.toggle() }) {
            HStack(spacing: 12) {
                box
                if let label {
                    Text(label)
                        .font(.blinker(size: 14))
                        .foregroundColor(Color.textVeryDark)
                    Spacer()
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var box: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(isChecked ? Color.primaryOrange : Color.white)
                .frame(width: 24, height: 24)
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(isChecked ? Color.primaryOrange : Color.sand7, lineWidth: 1)
                )
            if isChecked {
                Image(systemName: "checkmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
            }
        }
    }
}
