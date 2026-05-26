//
//  KYCFieldStyle.swift
//  Arvo
//
//  Created by Konrad on 08.04.2026.
//
//  Shared Figma-spec field styling for the KYC verification flow.

import SwiftUI
import DesignSystem

// MARK: - Figma color tokens
enum KYCColors {
    static let sand2 = Color(red: 37/255, green: 35/255, blue: 34/255)   // #252322
    static let sand4 = Color(red: 76/255, green: 71/255, blue: 68/255)   // #4c4744
    static let sand5 = Color(red: 106/255, green: 99/255, blue: 95/255)  // #6a635f
    static let cardOutline1 = Color(red: 130/255, green: 123/255, blue: 119/255).opacity(0.4) // #827B77 @ 40%
    static let cardFillMedium = Color(red: 251/255, green: 251/255, blue: 249/255) // #fbfbf9
    static let strokeSoft200 = Color(red: 214/255, green: 207/255, blue: 204/255) // #d6cfcc
    // State/Information (blue informational icons)
    static let infoBase = Color(red: 51/255, green: 92/255, blue: 255/255)        // #335cff
    static let infoLighter = Color(red: 235/255, green: 241/255, blue: 255/255)   // #ebf1ff
    // State/Success (green confirmation icons)
    static let successDark = Color(red: 95/255, green: 130/255, blue: 0/255)      // #5f8200
    static let successLighter = Color(red: 231/255, green: 237/255, blue: 221/255) // #e7eddd
    // State/Warning / Sumsub-orange (toasts in-progress + failed)
    static let warningBase = Color(red: 238/255, green: 79/255, blue: 0/255)      // #ee4f00 (Primary/Orange)
    static let warningLighter = Color(red: 255/255, green: 232/255, blue: 217/255) // #ffe8d9 (peach tint)
    // Icon / soft-100 — muted slate, used on the onboarding T&C / Referral icon
    // badges (a neutral document or people glyph on a near-white circle).
    static let iconSoft = Color(red: 104/255, green: 116/255, blue: 138/255)       // #68748a
    static let bgWeak25 = Color(red: 249/255, green: 250/255, blue: 252/255)       // #f9fafc
}

// MARK: - Field label

struct KYCFieldLabel: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.blinkerSemiBold(size: 16))
            .foregroundColor(KYCColors.sand5)
    }
}

// MARK: - Field container modifier

extension View {
    func kycFieldStyle() -> some View {
        self
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(height: 44)
            .background(KYCColors.cardFillMedium)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(KYCColors.cardOutline1, lineWidth: 1)
            )
    }
}

// MARK: - Dropdown button

struct KYCDropdownButton: View {
    let value: String
    let placeholder: String
    var leadingFlag: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let flag = leadingFlag {
                    Text(flag).font(.system(size: 20))
                }

                Text(value.isEmpty ? placeholder : value)
                    .font(.blinker(size: 16))
                    .foregroundColor(value.isEmpty ? KYCColors.sand5 : .black)

                Spacer()

                Image(systemName: "chevron.down")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(KYCColors.sand5)
                    .frame(width: 20, height: 20)
            }
            .kycFieldStyle()
        }
    }
}

// MARK: - Text input

struct KYCTextInput: View {
    @Binding var text: String
    let placeholder: String

    var body: some View {
        TextField("", text: $text, prompt: Text(placeholder).foregroundColor(KYCColors.sand5))
            .font(.blinker(size: 16))
            .foregroundColor(.black)
            .kycFieldStyle()
    }
}

// MARK: - KYC Buttons (44px height, 12px radius, matching Figma)

struct KYCPrimaryButton: View {
    let title: String
    let isEnabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: { if isEnabled { action() } }) {
            Text(title)
                .font(.blinkerSemiBold(size: 16))
                .textCase(.uppercase)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(Color.primaryOrange.opacity(isEnabled ? 1.0 : 0.6))
                .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

struct KYCSecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.blinkerSemiBold(size: 16))
                .textCase(.uppercase)
                .foregroundColor(KYCColors.sand2)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(KYCColors.cardOutline1, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Try Again Button (outlined with refresh icon)

struct KYCTryAgainButton: View {
    let title: String
    let action: () -> Void

    init(title: String = "Try Again", action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 16, weight: .semibold))
                Text(title)
                    .font(.blinkerSemiBold(size: 16))
                    .textCase(.uppercase)
            }
            .foregroundColor(KYCColors.sand2)
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(KYCColors.cardOutline1, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - KYC Sheet Container (bottom-docked sheet matching verification card style)

struct KYCSheetContainer<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 0) {
                content
                    .padding(.horizontal, 16)
                    .padding(.top, 24)
                    .padding(.bottom, 16)
                    .frame(maxWidth: .infinity)

                // Drag handle (matches verification card)
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(red: 136/255, green: 136/255, blue: 134/255)) // #888886
                    .frame(width: 64, height: 4)
                    .padding(.top, 6)
                    .padding(.bottom, 12)
            }
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .clipShape(
                UnevenRoundedRectangle(
                    topLeadingRadius: 32,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: 32
                )
            )
            .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: -5)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

// MARK: - KYC Notice Sheet (reusable: icon + title + subtitle + 1-2 buttons)

enum KYCNoticeButton {
    case primary(title: String, action: () -> Void)
    case secondary(title: String, action: () -> Void)
    case plainText(title: String, action: () -> Void)
}

enum KYCNoticeIconStyle {
    case information   // blue doc on light-blue circle (default for sheets)
    case success       // green shield on light-green circle (verification complete)
    case warning       // orange doc on peach circle (warnings)
}

struct KYCNoticeSheet: View {
    let iconSystemName: String
    let iconStyle: KYCNoticeIconStyle
    let title: String
    let subtitle: String
    let buttons: [KYCNoticeButton]

    init(
        iconSystemName: String,
        iconStyle: KYCNoticeIconStyle = .information,
        title: String,
        subtitle: String,
        buttons: [KYCNoticeButton]
    ) {
        self.iconSystemName = iconSystemName
        self.iconStyle = iconStyle
        self.title = title
        self.subtitle = subtitle
        self.buttons = buttons
    }

    var body: some View {
        ZStack {
            Color.clear.ignoresSafeArea()

            KYCSheetContainer {
                VStack(spacing: 24) {
                    ZStack {
                        Circle()
                            .fill(iconBackground)
                            .frame(width: 56, height: 56)
                        Image(systemName: iconSystemName)
                            .font(.system(size: 22))
                            .foregroundColor(iconForeground)
                    }

                    VStack(spacing: 12) {
                        Text(title)
                            .font(.blinkerSemiBold(size: 30))
                            .tracking(-1)
                            .foregroundColor(KYCColors.sand2)
                            .multilineTextAlignment(.center)

                        Text(subtitle)
                            .font(.blinker(size: 16))
                            .foregroundColor(KYCColors.sand4)
                            .lineSpacing(4)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)

                    VStack(spacing: 8) {
                        ForEach(0..<buttons.count, id: \.self) { idx in
                            switch buttons[idx] {
                            case .primary(let title, let action):
                                KYCPrimaryButton(title: title, isEnabled: true, action: action)
                            case .secondary(let title, let action):
                                KYCSecondaryButton(title: title, action: action)
                            case .plainText(let title, let action):
                                Button(action: action) {
                                    Text(title)
                                        .font(.blinkerSemiBold(size: 16))
                                        .foregroundColor(KYCColors.sand2)
                                        .frame(maxWidth: .infinity)
                                        .frame(height: 44)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.top, 4)
                }
                .padding(.horizontal, 16)
            }
        }
    }

    private var iconBackground: Color {
        switch iconStyle {
        case .information: return KYCColors.infoLighter
        case .success: return KYCColors.successLighter
        case .warning: return KYCColors.warningLighter
        }
    }

    private var iconForeground: Color {
        switch iconStyle {
        case .information: return KYCColors.infoBase
        case .success: return KYCColors.successDark
        case .warning: return KYCColors.warningBase
        }
    }
}

// MARK: - Flag emoji helper

func kycFlagEmoji(for countryCode: String) -> String {
    let base: UInt32 = 127397
    var result = ""
    for scalar in countryCode.uppercased().unicodeScalars {
        if let emojiScalar = UnicodeScalar(base + scalar.value) {
            result += String(Character(emojiScalar))
        }
    }
    return result.isEmpty ? "🏳️" : result
}
