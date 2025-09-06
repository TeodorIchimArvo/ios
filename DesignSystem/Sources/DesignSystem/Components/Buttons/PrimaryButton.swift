//
//  PrimaryButton.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 05.09.2025.
//

import SwiftUI

public enum PrimaryButtonStyle {
    case primary  // Orange background
    case destructive  // Dark red/maroon background
    case secondary  // Light gray/white background
    case darkGray  // Dark gray background
    case plain  // No background, just text
}

public enum PrimaryButtonState {
    case normal
    case pressed
    case disabled
    case hover
}

public struct PrimaryButton: View {
    let title: String
    let style: PrimaryButtonStyle
    let state: PrimaryButtonState
    let hasDropdown: Bool
    let action: () -> Void

    @State private var isPressed = false

    public init(
        title: String,
        style: PrimaryButtonStyle = .primary,
        state: PrimaryButtonState = .normal,
        hasDropdown: Bool = false,
        action: @escaping () -> Void = {}
    ) {
        self.title = title
        self.style = style
        self.state = state
        self.hasDropdown = hasDropdown
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(textColor)

                if hasDropdown {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(textColor)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(backgroundColor)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(borderColor, lineWidth: borderWidth)
            )
        }
        .disabled(state == .disabled)
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: isPressed)
        .onLongPressGesture(
            minimumDuration: 0, maximumDistance: .infinity,
            pressing: { pressing in
                if state != .disabled {
                    isPressed = pressing
                }
            }, perform: {})
    }

    private var backgroundColor: Color {
        switch (style, state) {
        case (.primary, .normal), (.primary, .hover):
            return Color(.primaryOrange)
        case (.primary, .pressed):
            return Color(.primaryOrange).opacity(0.8)
        case (.primary, .disabled):
            return Color(.primaryOrange).opacity(0.5)

        case (.destructive, .normal), (.destructive, .hover):
            return Color(.destructiveRed)
        case (.destructive, .pressed):
            return Color(.destructiveRed).opacity(0.8)
        case (.destructive, .disabled):
            return Color(.destructiveRed).opacity(0.5)

        case (.secondary, .normal), (.secondary, .hover):
            return Color.white
        case (.secondary, .pressed):
            return Color(.secondaryGray)
        case (.secondary, .disabled):
            return Color(.secondaryGray).opacity(0.5)

        case (.darkGray, .normal), (.darkGray, .hover):
            return Color(.buttonDarkGray)
        case (.darkGray, .pressed):
            return Color(.buttonDarkGray).opacity(0.8)
        case (.darkGray, .disabled):
            return Color(.buttonDarkGray).opacity(0.5)

        case (.plain, _):
            return Color.clear
        }
    }

    private var textColor: Color {
        switch (style, state) {
        case (.primary, _), (.destructive, _), (.darkGray, _):
            return state == .disabled ? .white.opacity(0.7) : .white
        case (.secondary, _), (.plain, _):
            return state == .disabled ? .gray : .black
        }
    }

    private var borderColor: Color {
        switch style {
        case .primary, .destructive, .darkGray, .plain:
            return .clear
        case .secondary:
            return state == .disabled ? .gray.opacity(0.3) : .gray.opacity(0.2)
        }
    }

    private var borderWidth: CGFloat {
        switch style {
        case .primary, .destructive, .darkGray, .plain:
            return 0
        case .secondary:
            return 1
        }
    }
}

// MARK: - Preview
struct PrimaryButton_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            // Plain text buttons
            HStack(spacing: 12) {
                PrimaryButton(title: "Mint", style: .plain)
                PrimaryButton(title: "Mint", style: .plain, hasDropdown: true)
                PrimaryButton(title: "Mint", style: .plain, hasDropdown: true)
            }

            // Primary style variants
            HStack(spacing: 12) {
                PrimaryButton(title: "Mint", style: .primary, state: .normal)
                PrimaryButton(title: "Mint", style: .primary, state: .pressed)
                PrimaryButton(title: "Mint", style: .primary, state: .disabled)
            }

            // Primary with dropdown
            HStack(spacing: 12) {
                PrimaryButton(title: "Portfolio", style: .primary, hasDropdown: true)
                PrimaryButton(
                    title: "Portfolio", style: .primary, state: .pressed, hasDropdown: true)
            }

            // Destructive style variants
            HStack(spacing: 12) {
                PrimaryButton(title: "Mint", style: .destructive)
                PrimaryButton(title: "Mint", style: .destructive, state: .pressed)
                PrimaryButton(title: "Mint", style: .destructive, state: .disabled)
            }

            // Destructive with dropdown
            HStack(spacing: 12) {
                PrimaryButton(title: "Mint", style: .destructive, hasDropdown: true)
                PrimaryButton(title: "Portfolio", style: .destructive, hasDropdown: true)
            }

            // Secondary style variants
            HStack(spacing: 12) {
                PrimaryButton(title: "Mint", style: .secondary)
                PrimaryButton(title: "Mint", style: .secondary, state: .pressed)
                PrimaryButton(title: "Mint", style: .secondary, state: .disabled)
            }

            // Secondary with dropdown
            HStack(spacing: 12) {
                PrimaryButton(title: "Portfolio", style: .secondary, hasDropdown: true)
                PrimaryButton(
                    title: "Portfolio", style: .secondary, state: .pressed, hasDropdown: true)
            }

            // Dark Gray style variants
            HStack(spacing: 12) {
                PrimaryButton(title: "Mint", style: .darkGray)
                PrimaryButton(title: "Mint", style: .darkGray, state: .pressed)
                PrimaryButton(title: "Mint", style: .darkGray, state: .disabled)
            }

            // Dark Gray with dropdown
            HStack(spacing: 12) {
                PrimaryButton(title: "Mint", style: .darkGray, hasDropdown: true)
                PrimaryButton(title: "Mint", style: .darkGray, state: .pressed, hasDropdown: true)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .previewLayout(.sizeThatFits)
    }
}
