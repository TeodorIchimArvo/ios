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

public enum PrimaryButtonBorderMode {
    case rounded  // Fully rounded corners
    case medium   // 12pt radius
    case square   // Little radius corners
}

public enum PrimaryButtonWidthMode {
    case fitContent  // Size to content
    case fullWidth   // Fill available width
}

public struct PrimaryButton: View {
    let title: String
    let style: PrimaryButtonStyle
    let state: PrimaryButtonState
    let hasDropdown: Bool
    let iconName: String?
    let iconColored: Bool
    /// Optional leading SF Symbol, rendered before the title in the text
    /// colour. Use for system glyphs (e.g. `"plus"`); `iconName` remains for
    /// bundled asset icons.
    let systemIconName: String?
    let fontSize: CGFloat
    let borderMode: PrimaryButtonBorderMode
    let widthMode: PrimaryButtonWidthMode
    let action: () -> Void
    let disabledAction: (() -> Void)?

    @State private var isPressed = false

    public init(
        title: String,
        style: PrimaryButtonStyle = .primary,
        state: PrimaryButtonState = .normal,
        hasDropdown: Bool = false,
        iconName: String? = nil,
        iconColored: Bool = false,
        systemIconName: String? = nil,
        fontSize: CGFloat = 16,
        borderMode: PrimaryButtonBorderMode = .square,
        widthMode: PrimaryButtonWidthMode = .fitContent,
        action: @escaping () -> Void = {},
        disabledAction: (() -> Void)? = nil
    ) {
        self.title = title
        self.style = style
        self.state = state
        self.hasDropdown = hasDropdown
        self.iconName = iconName
        self.iconColored = iconColored
        self.systemIconName = systemIconName
        self.fontSize = fontSize
        self.borderMode = borderMode
        self.widthMode = widthMode
        self.action = action
        self.disabledAction = disabledAction
    }

    public var body: some View {
        Button(action: {
            if state == .disabled {
                disabledAction?()
            } else {
                action()
            }
        }) {
            HStack(spacing: 8) {
                if widthMode == .fullWidth {
                    Spacer()
                }
                
                if let systemIconName = systemIconName {
                    Image(systemName: systemIconName)
                        .font(.system(size: fontSize + 4, weight: .semibold))
                        .foregroundStyle(iconColor)
                }

                if let iconName = iconName {
                    if iconColored {
                        Image(iconName, bundle: Bundle.module)
                            .resizable()
                            .renderingMode(.original)
                            .frame(width: 16, height: 16)
                    } else {
                        Image(iconName, bundle: Bundle.module)
                            .resizable()
                            .renderingMode(.template)
                            .frame(width: 16, height: 16)
                            .foregroundStyle(iconColor)
                    }
                }
                
                Text(title)
                    .font(.blinkerSemiBold(size: fontSize))
                    .foregroundStyle(textColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                if hasDropdown {
                    Image(systemName: "chevron.down")
                        .font(.blinkerSemiBold(size: 12))
                        .foregroundStyle(textColor)
                }
                
                if widthMode == .fullWidth {
                    Spacer()
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(backgroundColor)
            .cornerRadius(cornerRadius)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(borderColor, lineWidth: borderWidth)
            )
        }
        .frame(maxWidth: widthMode == .fullWidth ? .infinity : nil)
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: isPressed)
        .onLongPressGesture(
            minimumDuration: 0, maximumDistance: .infinity,
            pressing: { pressing in
                isPressed = pressing
            }, perform: {})
    }

    private var backgroundColor: Color {
        switch (style, state) {
        case (.primary, .normal), (.primary, .hover):
            return Color(.primaryOrange)
        case (.primary, .pressed):
            return Color(.primaryOrange).opacity(0.8)
        case (.primary, .disabled):
            return Color(.primaryOrange).opacity(0.6)

        case (.destructive, .normal), (.destructive, .hover):
            return Color(.destructiveRed)
        case (.destructive, .pressed):
            return Color(.destructiveRed).opacity(0.8)
        case (.destructive, .disabled):
            return Color(.destructiveRed).opacity(0.5)

        case (.secondary, .normal), (.secondary, .hover):
            return Color.clear
        case (.secondary, .pressed):
            return Color(.secondaryGray)
        case (.secondary, .disabled):
            return Color.clear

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
            let outline = Color(red: 191/255, green: 191/255, blue: 186/255) // #BFBFBA
            return state == .disabled ? outline.opacity(0.6) : outline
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
    
    private var iconColor: Color {
        switch (style, state) {
        case (.primary, _), (.destructive, _), (.darkGray, _):
            return state == .disabled ? .white.opacity(0.7) : .white
        case (.secondary, _), (.plain, _):
            return state == .disabled ? .gray : .black
        }
    }
    
    private var cornerRadius: CGFloat {
        switch borderMode {
        case .rounded:
            return 20  // Fully rounded corners
        case .medium:
            return 12  // Medium radius
        case .square:
            return 8   // Little radius corners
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
            
            // Secondary with icons (square)
            HStack(spacing: 12) {
                PrimaryButton(title: "Capital Appreciation", style: .secondary, iconName: "plant_fill", fontSize: 14, borderMode: .square)
                PrimaryButton(title: "Balanced", style: .secondary, iconName: "mingcute_balance", fontSize: 14, borderMode: .square)
                PrimaryButton(title: "High Yield", style: .secondary, iconName: "two_coins", fontSize: 14, borderMode: .square)
            }
            
            // Secondary with icons (rounded)
            HStack(spacing: 12) {
                PrimaryButton(title: "Capital Appreciation", style: .secondary, iconName: "plant_fill", fontSize: 14, borderMode: .rounded)
                PrimaryButton(title: "Balanced", style: .secondary, iconName: "mingcute_balance", fontSize: 14, borderMode: .rounded)
                PrimaryButton(title: "High Yield", style: .secondary, iconName: "two_coins", fontSize: 14, borderMode: .rounded)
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
