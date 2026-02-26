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
        VStack(alignment: .leading, spacing: 12) {
            header
            cardArea
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 12) {
            Text("How it Works")
                .font(.blinkerSemiBold(size: 20))
                .foregroundStyle(Color.textVeryDark)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 8) {
                navButton(isBack: true)
                navButton(isBack: false)
            }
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
            Image(systemName: isBack ? "arrow.left" : "arrow.right")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.textVeryDark)
                .frame(width: 30, height: 30)
                .background(Color.white)
                .clipShape(Circle())
                .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
        .opacity(isDisabled ? 0.5 : 1.0)
    }

    // MARK: - Card Area

    private var cardArea: some View {
        ZStack {
            ForEach(steps.indices, id: \.self) { index in
                if index == currentStep {
                    StepCard(model: steps[index])
                        .transition(.opacity)
                }
            }
        }
        .animation(.easeInOut(duration: 0.25), value: currentStep)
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
