//
//  WalletPlaceholderCard.swift
//  DesignSystem
//

import SwiftUI

/// The large wallet "placeholder" card used for both the empty-activity
/// and KYC-required states: a faint skyline background with a greyed
/// skeleton row, and a centered title / message / CTA on top. All copy
/// and the action are injected — this component carries no domain logic.
public struct WalletPlaceholderCard: View {
    private let title: String
    private let message: String
    private let actionTitle: String
    private let isPrimaryAction: Bool
    private let action: () -> Void

    /// - Parameters:
    ///   - title: Bold headline shown centered in the card.
    ///   - message: Supporting sentence under the title.
    ///   - actionTitle: CTA button label.
    ///   - isPrimaryAction: `true` renders the orange filled button
    ///     (KYC), `false` the bordered-neutral button (empty state).
    ///   - action: Invoked when the CTA is tapped.
    public init(
        title: String,
        message: String,
        actionTitle: String,
        isPrimaryAction: Bool,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.isPrimaryAction = isPrimaryAction
        self.action = action
    }

    public var body: some View {
        Image.walletPlaceholderBackground
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity)
            .overlay(alignment: .top) {
                skeletonRow
                    .padding(12)
            }
            .overlay(alignment: .top) {
                // Fades the bottom of the skeleton into white before the
                // copy, leaving the skyline at the very bottom visible.
                VStack(spacing: 0) {
                    LinearGradient(
                        colors: [Color.white.opacity(0), Color.white],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: 170)
                    Spacer(minLength: 0)
                }
                .allowsHitTesting(false)
            }
            .overlay {
                content
                    .padding(.horizontal, 24)
            }
            .background(Color.white)
            .cornerRadius(16)
            .clipped()
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.strokeSoft100, lineWidth: 1)
            }
    }

    // MARK: - Private Views

    private var content: some View {
        VStack(spacing: 12) {
            VStack(spacing: 4) {
                Text(title)
                    .font(.blinkerSemiBold(size: 18))
                    .foregroundColor(Color.textVeryDarkGray)
                    .multilineTextAlignment(.center)
                Text(message)
                    .font(.blinker(size: 14))
                    .foregroundColor(Color.textVeryDarkGray)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }

            actionButton
        }
    }

    private var actionButton: some View {
        Button(action: action) {
            Text(actionTitle)
                .font(.blinkerSemiBold(size: 16))
                .foregroundColor(isPrimaryAction ? .white : Color.textVeryDarkGray)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(isPrimaryAction ? Color.primaryOrange : Color.cardBackgroundLight)
                .cornerRadius(12)
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isPrimaryAction ? Color.clear : Color.strokeSoft200, lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
    }

    private var skeletonRow: some View {
        let block = Color.tagBackgroundGray
        return VStack(spacing: 8) {
            // Row 1 — leading 32x32 chip + trailing 54x21.
            HStack {
                RoundedRectangle(cornerRadius: 4).fill(block).frame(width: 32, height: 32)
                Spacer()
                RoundedRectangle(cornerRadius: 4).fill(block).frame(width: 54, height: 21)
            }
            VStack(spacing: 9) {
                // Row 2 — wide leading bar (title) + 85x19.
                HStack {
                    RoundedRectangle(cornerRadius: 4).fill(block).frame(width: 174, height: 19)
                    Spacer()
                    RoundedRectangle(cornerRadius: 4).fill(block).frame(width: 85, height: 19)
                }
                // Row 3 — shorter leading bar (between row 1 & row 2
                // widths) and a smaller height.
                HStack {
                    RoundedRectangle(cornerRadius: 4).fill(block).frame(width: 89, height: 10)
                    Spacer()
                    RoundedRectangle(cornerRadius: 4).fill(block).frame(width: 48, height: 10)
                }
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.03), radius: 2, x: 0, y: 1)
    }
}
