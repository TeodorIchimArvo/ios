//
//  StepCardExample.swift
//  DesignSystem
//
//  Created by Konrad on 01.09.2025.
//

import SwiftUI

public struct StepCardExample: View {
    public init() {}

    public var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 32) {
                    StepCardCarousel(steps: howItWorksSteps)
                }
                .padding()
            }
            .background(Color.uiBackground)
            .navigationTitle("Step Card Examples")
        }
    }

    // MARK: - Sample Data

    private var howItWorksSteps: [StepCardModel] {
        [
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
        ]
    }
}

// MARK: - Preview

struct StepCardExample_Previews: PreviewProvider {
    static var previews: some View {
        StepCardExample()
    }
}
