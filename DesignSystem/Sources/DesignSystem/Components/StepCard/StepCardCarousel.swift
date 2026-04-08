//
//  StepCardCarousel.swift
//  DesignSystem
//
//  Created by Konrad on 01.09.2025.
//

import SwiftUI

// MARK: - StepCardCarousel

/// A "How it Works" pager component with a header and step-by-step navigation.
///
/// Renders a "How it Works" title row with back/forward navigation buttons
/// above a `StepCard` that cross-fades between steps when tapping the arrows.
/// The back button is dimmed on the first step; the forward button on the last.
///
/// Usage:
/// ```swift
/// StepCardCarousel(steps: [
///     StepCardModel(stepNumber: 1, totalSteps: 4,
///                  title: "Make an Investment",
///                  description: "Credit Card or Bank Wire",
///                  illustration: Image.stepCardSteps),
///     // ...
/// ])
/// ```
public struct StepCardCarousel: View {

    // MARK: - Properties

    @State private var currentStep: Int = 0
    private let steps: [StepCardModel]

    // MARK: - Initialization

    public init(steps: [StepCardModel]) {
        self.steps = steps
    }

    // MARK: - Body

    public var body: some View {
        cardArea
    }

    // MARK: - Card Area

    private var cardArea: some View {
        ZStack(alignment: .topTrailing) {
            ZStack {
                ForEach(steps.indices, id: \.self) { index in
                    if index == currentStep {
                        StepCard(model: steps[index])
                            .transition(.opacity)
                    }
                }
            }
            .animation(.easeInOut(duration: 0.25), value: currentStep)

            navButtons
        }
    }

    // MARK: - Navigation

    private var navButtons: some View {
        HStack(spacing: 8) {
            navButton(isBack: true)
            navButton(isBack: false)
        }
    }

    private func navButton(isBack: Bool) -> some View {
        let isDisabled = isBack ? currentStep == 0 : currentStep == steps.count - 1
        return Button(action: {
            let next = isBack ? currentStep - 1 : currentStep + 1
            guard next >= 0 && next < steps.count else { return }
            withAnimation(.easeInOut(duration: 0.25)) {
                currentStep = next
            }
        }) {
            Image(systemName: isBack ? "chevron.left" : "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(isDisabled ? Color.outline1 : Color.textVeryDarkGray)
                .frame(width: 28, height: 28)
                .background(Color.cardFillMedium)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
    }
}

// MARK: - Preview

#Preview("Step Card Carousel") {
    StepCardCarousel(steps: [
        StepCardModel(
            stepNumber: 1,
            totalSteps: 4,
            title: "Make an Investment",
            description: "Credit Card or Bank Wire",
            illustration: Image.stepCardSteps
        ),
        StepCardModel(
            stepNumber: 2,
            totalSteps: 4,
            title: "Leave the purchasing logistics to us",
            description: "We handle the purchase, transfer the Title Deed, and issue your SPV shares.",
            illustration: Image.stepCardAgreement
        ),
        StepCardModel(
            stepNumber: 3,
            totalSteps: 4,
            title: "Earn a Monthly Rental Return",
            description: "Effortless income - rental payments land directly in your Arvo Wallet.",
            illustration: Image.stepCardCalendar
        ),
        StepCardModel(
            stepNumber: 4,
            totalSteps: 4,
            title: "Earn from Value Growth",
            description: "Your property will be valued with reports available every quarter.",
            illustration: Image.stepCardGrowth
        ),
    ])
    .padding(16)
    .background(Color.uiBackground)
}
