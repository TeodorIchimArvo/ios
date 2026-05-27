//
//  IconStepListSheet.swift
//  DesignSystem
//

import SwiftUI

/// Reusable bottom-sheet content for ordered, icon-led informational steps.
/// Used for "How To Earn Rewards" and intended for future flows such as
/// "What is KYC?" or "How fractional ownership works".
///
/// This is pure content; host it inside whatever sheet container the call
/// site already uses (e.g. `ScrollableBottomSheet` or `.sheet`).
public struct IconStepListSheet: View {

    // MARK: - Step

    /// A single ordered, icon-led informational step.
    public struct Step: Identifiable, Sendable {
        public let id: UUID
        public let icon: Image
        public let iconTint: Color
        public let title: String
        public let detail: String

        /// Creates a step.
        /// - Parameters:
        ///   - id: Stable identity. Defaults to a fresh `UUID`.
        ///   - icon: The leading icon rendered inside a tinted circle.
        ///   - iconTint: The tint applied to the icon and its circle.
        ///   - title: The step's headline.
        ///   - detail: The explanatory body copy beneath the title.
        public init(
            id: UUID = UUID(),
            icon: Image,
            iconTint: Color,
            title: String,
            detail: String
        ) {
            self.id = id
            self.icon = icon
            self.iconTint = iconTint
            self.title = title
            self.detail = detail
        }
    }

    // MARK: - Properties

    private let title: String
    private let steps: [Step]
    private let dismissTitle: String?
    private let onDismiss: (() -> Void)?

    // MARK: - Initialization

    /// Creates an icon-step list sheet.
    /// - Parameters:
    ///   - title: The sheet's headline.
    ///   - steps: The ordered steps rendered in sequence.
    ///   - dismissTitle: The dismiss button title, or `nil` to hide the button.
    ///   - onDismiss: The dismiss button action, or `nil` to hide the button.
    public init(
        title: String,
        steps: [Step],
        dismissTitle: String? = nil,
        onDismiss: (() -> Void)? = nil
    ) {
        self.title = title
        self.steps = steps
        self.dismissTitle = dismissTitle
        self.onDismiss = onDismiss
    }

    // MARK: - Body

    public var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(title)
                .font(.blinkerBold(size: 22))
                .foregroundStyle(Color.textDarkGray)
                .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 16) {
                ForEach(steps) { step in
                    stepRow(step)
                }
            }

            if let dismissTitle, let onDismiss {
                PrimaryButton(
                    title: dismissTitle,
                    style: .primary,
                    widthMode: .fullWidth,
                    action: onDismiss
                )
                .padding(.top, 4)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 16)
    }

    // MARK: - Private

    private func stepRow(_ step: Step) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            iconCircle(for: step)
            Text(step.title)
                .font(.blinkerSemiBold(size: 16))
                .foregroundStyle(Color.textDarkGray)
            Text(step.detail)
                .font(.blinker(size: 14))
                .foregroundStyle(Color.textMediumGray)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func iconCircle(for step: Step) -> some View {
        ZStack {
            Circle()
                .fill(step.iconTint.opacity(0.15))
                .frame(width: 40, height: 40)
            step.icon
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .frame(width: 20, height: 20)
                .foregroundStyle(step.iconTint)
        }
    }
}

// MARK: - Preview

#Preview("IconStepListSheet") {
    let steps: [IconStepListSheet.Step] = [
        .init(
            icon: Image(systemName: "person.crop.circle.badge.checkmark"),
            iconTint: .primaryOrange,
            title: "Complete verification",
            detail: "Verify your identity once to unlock investing and rewards."
        ),
        .init(
            icon: Image(systemName: "building.2.fill"),
            iconTint: .stateInformationBase,
            title: "Invest in properties",
            detail: "Each property you invest in counts toward milestone rewards."
        ),
        .init(
            icon: Image(systemName: "gift.fill"),
            iconTint: .primaryGreen,
            title: "Earn AED rewards",
            detail: "Rewards land in your wallet automatically when a milestone is reached."
        )
    ]

    return ScrollView {
        VStack(spacing: 24) {
            ZStack {
                Color.white
                IconStepListSheet(
                    title: "How To Earn Rewards",
                    steps: steps,
                    dismissTitle: "Got it",
                    onDismiss: {}
                )
            }
            .clipShape(RoundedRectangle(cornerRadius: 20))

            ZStack {
                Color.black
                IconStepListSheet(
                    title: "How To Earn Rewards",
                    steps: steps
                )
            }
            .clipShape(RoundedRectangle(cornerRadius: 20))
        }
        .padding()
    }
    .background(Color.uiBackground)
}
