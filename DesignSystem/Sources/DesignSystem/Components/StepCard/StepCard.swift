//
//  StepCard.swift
//  DesignSystem
//
//  Created by Konrad on 01.09.2025.
//

import SwiftUI

// MARK: - StepCard

/// A single step card for the "How it Works" pager.
///
/// Displays a step badge, title, description, illustration, and an animated
/// progress bar at the bottom. Intended to be embedded in `StepCardCarousel`.
///
/// Usage:
/// ```swift
/// StepCard(model: StepCardModel(
///     stepNumber: 1,
///     totalSteps: 4,
///     title: "Make an Investment",
///     description: "Credit Card or Bank Wire",
///     illustration: Image.stepCardSteps
/// ))
/// ```
public struct StepCard: View {

    // MARK: - Properties

    private let model: StepCardModel

    // MARK: - Initialization

    public init(model: StepCardModel) {
        self.model = model
    }

    // MARK: - Body

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            stepBadge
            contentRow
            progressBar
        }
    }

    // MARK: - Content Row

    @ViewBuilder
    private var contentRow: some View {
        switch model.layout {
        case .inline:
            HStack(alignment: .top, spacing: 0) {
                titleAndDescription
                Spacer(minLength: 12)
                illustrationView
            }
        case .bottomTrailing:
            HStack(alignment: .bottom, spacing: 0) {
                titleAndDescription
                    .layoutPriority(1)
                Spacer(minLength: 12)
                illustrationView
            }
        }
    }

    private var stepBadge: some View {
        Text("\(model.stepNumber) of \(model.totalSteps)")
            .font(.blinkerSemiBold(size: 12))
            .foregroundStyle(Color.white)
            .padding(.horizontal, 6)
            .padding(.vertical, 4)
            .background(Color.mortar2)
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var titleAndDescription: some View {
        VStack(alignment: .leading, spacing: 6) {
            if !model.title.isEmpty {
                Text(model.title)
                    .font(.blinkerSemiBold(size: 18))
                    .foregroundStyle(Color.textVeryDarkGray)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let badge = model.statusBadge {
                statusBadgeView(badge)
            }

            Text(model.description)
                .font(.blinker(size: 14))
                .foregroundStyle(Color.coolGray90)
                .fixedSize(horizontal: false, vertical: true)

            if let secondaryTitle = model.secondaryTitle {
                Text(secondaryTitle)
                    .font(.blinkerSemiBold(size: 18))
                    .foregroundStyle(Color.textVeryDarkGray)
            }

            if let currency = model.currencyDisplay {
                CurrencyText.semiBold(
                    value: currency.amount,
                    size: 18,
                    color: currency.color
                )
            }

            if let actionButton = model.actionButton {
                actionButtonView(actionButton)
            }
        }
    }

    // MARK: - Action Button

    private func actionButtonView(_ button: StepCardActionButton) -> some View {
        Button(action: { button.action?() }) {
            Text(button.title)
                .font(.blinkerSemiBold(size: 14))
                .foregroundStyle(Color.textVeryDarkGray)
                .padding(.horizontal, 12)
                .frame(height: 28)
                .background(Color.cardFillMedium)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .opacity(button.isEnabled ? 1.0 : 0.6)
        .disabled(!button.isEnabled)
    }

    // MARK: - Status Badge

    private func statusBadgeView(_ badge: StepCardStatusBadge) -> some View {
        HStack(spacing: 4) {
            Image(systemName: badge.systemIconName)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(badge.textColor)
                .frame(width: 16, height: 16)
            Text(badge.text)
                .font(.blinkerSemiBold(size: 12))
                .foregroundStyle(badge.textColor)
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .background(badge.backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    // MARK: - Illustration

    private var illustrationView: some View {
        model.illustration
            .resizable()
            .scaledToFit()
            .frame(width: 80, height: 84)
    }

    // MARK: - Progress Bar

    private var progressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.mortar4)
                    .frame(height: 7)

                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.primaryOrange)
                    .frame(
                        width: geo.size.width * CGFloat(model.stepNumber) / CGFloat(model.totalSteps),
                        height: 7
                    )
                    .animation(.easeInOut(duration: 0.4), value: model.stepNumber)
            }
        }
        .frame(height: 7)
    }
}

// MARK: - Preview

#Preview("Step Card") {
    VStack(spacing: 16) {
        StepCard(model: StepCardModel(
            stepNumber: 1,
            totalSteps: 4,
            title: "Make an Investment",
            description: "Credit Card or Bank Wire",
            illustration: Image.stepCardSteps
        ))
        StepCard(model: StepCardModel(
            stepNumber: 3,
            totalSteps: 4,
            title: "Earn a Monthly Rental Return",
            description: "Effortless income - rental payments land directly in your Arvo Wallet.",
            illustration: Image.stepCardCalendar
        ))
    }
    .padding(16)
    .background(Color.uiBackground)
}
