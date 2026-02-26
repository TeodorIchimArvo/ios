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
            contentRow
            progressBar
        }
        .padding(12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Content Row

    private var contentRow: some View {
        HStack(alignment: .top, spacing: 0) {
            stepDetails
            Spacer(minLength: 12)
            illustrationView
        }
    }

    // MARK: - Step Details

    private var stepDetails: some View {
        VStack(alignment: .leading, spacing: 16) {
            stepBadge
            titleAndDescription
        }
    }

    private var stepBadge: some View {
        Text("Step \(model.stepNumber)/\(model.totalSteps)")
            .font(.blinkerSemiBold(size: 12))
            .foregroundStyle(Color.white)
            .padding(.horizontal, 6)
            .padding(.vertical, 4)
            .background(Color.mortar2)
            .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var titleAndDescription: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(model.title)
                .font(.blinkerSemiBold(size: 18))
                .foregroundStyle(Color.textVeryDarkGray)
                .fixedSize(horizontal: false, vertical: true)

            Text(model.description)
                .font(.blinker(size: 14))
                .foregroundStyle(Color.coolGray90)
                .fixedSize(horizontal: false, vertical: true)
        }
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
