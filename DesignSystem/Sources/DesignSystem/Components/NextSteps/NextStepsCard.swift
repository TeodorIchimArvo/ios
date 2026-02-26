//
//  NextStepsCard.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 21.02.2026.
//

import SwiftUI

// MARK: - NextStepsCard

/// A unified card that shows what investors can expect after funding closes.
///
/// Combines two visually connected sections into one component:
/// - **Top**: a section title, an optional expandable Documents accordion, and a list
///   of step rows — each with a title, description, and trailing illustration.
/// - **Bottom**: a call-to-action footer with a question prompt and a "Message Us" button.
///
/// The two sections share the same white background and 16 pt corner radius so they
/// render as a single contiguous card, matching the two-piece Figma design
/// (node 6001-11241 top + node 6001-11348 bottom).
///
/// Usage:
/// ```swift
/// NextStepsCard(
///     title: "Next Steps",
///     steps: [
///         NextStepItem(
///             title: "Receive Property Documents",
///             description: "All investors receive share certificates…",
///             illustration: Image.nextStepsDocument
///         )
///     ],
///     documents: property.documents,
///     questionText: "Have more questions about this property?",
///     ctaTitle: "Message Us",
///     onCTA: { /* open chat */ }
/// )
/// ```
public struct NextStepsCard: View {

    // MARK: - Properties

    private let title: String
    private let steps: [NextStepItem]
    private let documents: [InvestmentStrategyDocumentItem]
    private let questionText: String
    private let ctaTitle: String
    private let onCTA: () -> Void

    // MARK: - Initialization

    public init(
        title: String,
        steps: [NextStepItem],
        documents: [InvestmentStrategyDocumentItem] = [],
        questionText: String,
        ctaTitle: String,
        onCTA: @escaping () -> Void
    ) {
        self.title = title
        self.steps = steps
        self.documents = documents
        self.questionText = questionText
        self.ctaTitle = ctaTitle
        self.onCTA = onCTA
    }

    // MARK: - Body

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            topSection
            Divider()
                .background(Color.sand8)
            bottomSection
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
        )
    }

    // MARK: - Top Section

    private var topSection: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 12) {
                Text(title)
                    .font(.blinkerSemiBold(size: 18))
                    .foregroundStyle(Color.textVeryDarkGray)

                if !documents.isEmpty {
                    DocumentsDropdown(documents: documents)
                }
            }
            .zIndex(1)

            ForEach(steps) { step in
                stepRow(for: step)
            }
        }
        .padding(16)
    }

    // MARK: - Step Row

    private func stepRow(for step: NextStepItem) -> some View {
        HStack(alignment: .top, spacing: 18) {
            VStack(alignment: .leading, spacing: 2) {
                Text(step.title)
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundStyle(Color.textVeryDarkGray)

                Text(step.description)
                    .font(.blinker(size: 14))
                    .foregroundStyle(Color.coolGray90)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            step.illustration
                .resizable()
                .scaledToFit()
                .frame(width: 64, height: 64)
        }
    }

    // MARK: - Bottom Section (CTA)

    private var bottomSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(questionText)
                .font(.blinkerSemiBold(size: 18))
                .foregroundStyle(Color.textVeryDarkGray)
                .fixedSize(horizontal: false, vertical: true)

            Button(action: onCTA) {
                HStack(spacing: 6) {
                    Spacer()
                    Text(ctaTitle)
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundStyle(.white)
                    Image(systemName: "message.circle")
                        .font(.system(size: 20))
                        .foregroundStyle(.white)
                    Spacer()
                }
                .frame(height: 44)
                .background(Color.primaryOrange)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
        }
        .padding(16)
    }
}

// MARK: - Preview

#Preview("Next Steps Card") {
    ScrollView {
        NextStepsCard(
            title: "Next Steps",
            steps: [
                NextStepItem(
                    title: "Receive Property Documents",
                    description: "All investors receive share certificates, issued in their name, representing ownership in the company that holds the Title Deed for this property.",
                    illustration: Image.nextStepsDocument
                ),
                NextStepItem(
                    title: "Automatic Rent Payments",
                    description: "Payments are sent monthly directly to your Bricks wallet. Reinvest or Withdraw, do anything you like!",
                    illustration: Image.nextStepsRentPayment
                ),
                NextStepItem(
                    title: "Transparency throughout",
                    description: "Any commercial contracts or invoices charged to the property will be available in real time!",
                    illustration: Image.nextStepsTransparency
                ),
                NextStepItem(
                    title: "Be an owner, without the hassle",
                    description: "As an owner, you enjoy rental income and Value Growth from the Dubai real estate market without ever having to manage the logistics.",
                    illustration: Image.nextStepsOwnership
                )
            ],
            documents: [
                InvestmentStrategyDocumentItem(
                    title: "Investment Memo",
                    description: "Hartland Greens 6112",
                    onOpenEnglish: {},
                    onOpenArabic: {}
                ),
                InvestmentStrategyDocumentItem(
                    title: "Title Deed",
                    badge: "Sample",
                    onOpenEnglish: {},
                    onOpenArabic: {}
                ),
                InvestmentStrategyDocumentItem(
                    title: "Share Certificate",
                    badge: "Sample",
                    onOpenEnglish: {},
                    onOpenArabic: {}
                ),
            ],
            questionText: "Have more questions about this property?",
            ctaTitle: "Message Us",
            onCTA: { print("Message Us tapped") }
        )
        .padding(16)
    }
    .background(Color.uiBackground)
}
