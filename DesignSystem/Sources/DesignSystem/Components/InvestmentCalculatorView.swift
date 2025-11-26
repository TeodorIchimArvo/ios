import SwiftUI

public struct InvestmentCalculatorView: View {
    @Environment(\.dismiss) private var dismiss

    // MARK: - Text Parameters
    let titleText: String
    let initialInvestmentTitleText: String
    let propertyGrowthTitleText: String
    let expectedAnnualYieldTitleText: String
    let projectedReturnTitleText: String
    let projectedReturnText: String
    let projectedReturnSuffixText: String
    let viewChartButtonText: String

    // MARK: - Row Values
    let initialInvestmentValueText: String
    let propertyGrowthValueText: String
    let expectedAnnualYieldValueText: String

    // MARK: - Row Actions
    let onDecrementInitialInvestment: () -> Void
    let onIncrementInitialInvestment: () -> Void
    let onDecrementGrowth: () -> Void
    let onIncrementGrowth: () -> Void
    let onDecrementAnnualYield: () -> Void
    let onIncrementAnnualYield: () -> Void
    let onViewChart: () -> Void
    let onDismiss: (() -> Void)?

    public init(
        titleText: String,
        initialInvestmentTitleText: String,
        propertyGrowthTitleText: String,
        expectedAnnualYieldTitleText: String,
        projectedReturnTitleText: String,
        projectedReturnText: String,
        projectedReturnSuffixText: String,
        viewChartButtonText: String,
        initialInvestmentValueText: String,
        propertyGrowthValueText: String,
        expectedAnnualYieldValueText: String,
        onDecrementInitialInvestment: @escaping () -> Void,
        onIncrementInitialInvestment: @escaping () -> Void,
        onDecrementGrowth: @escaping () -> Void,
        onIncrementGrowth: @escaping () -> Void,
        onDecrementAnnualYield: @escaping () -> Void,
        onIncrementAnnualYield: @escaping () -> Void,
        onViewChart: @escaping () -> Void,
        onDismiss: (() -> Void)? = nil
    ) {
        self.titleText = titleText
        self.initialInvestmentTitleText = initialInvestmentTitleText
        self.propertyGrowthTitleText = propertyGrowthTitleText
        self.expectedAnnualYieldTitleText = expectedAnnualYieldTitleText
        self.projectedReturnTitleText = projectedReturnTitleText
        self.projectedReturnText = projectedReturnText
        self.projectedReturnSuffixText = projectedReturnSuffixText
        self.viewChartButtonText = viewChartButtonText
        self.initialInvestmentValueText = initialInvestmentValueText
        self.propertyGrowthValueText = propertyGrowthValueText
        self.expectedAnnualYieldValueText = expectedAnnualYieldValueText
        self.onDecrementInitialInvestment = onDecrementInitialInvestment
        self.onIncrementInitialInvestment = onIncrementInitialInvestment
        self.onDecrementGrowth = onDecrementGrowth
        self.onIncrementGrowth = onIncrementGrowth
        self.onDecrementAnnualYield = onDecrementAnnualYield
        self.onIncrementAnnualYield = onIncrementAnnualYield
        self.onViewChart = onViewChart
        self.onDismiss = onDismiss
    }

    public var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                Text(titleText)
                    .font(.headline)
                    .foregroundColor(.black)
                Spacer()
                Button {
                    onDismiss?() ?? dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.gray)
                }
            }

            // Initial Investment Row
            inputRow(
                title: initialInvestmentTitleText,
                value: initialInvestmentValueText,
                decrement: onDecrementInitialInvestment,
                increment: onIncrementInitialInvestment
            )

            // Property Value Growth Row
            inputRow(
                title: propertyGrowthTitleText,
                value: propertyGrowthValueText,
                decrement: onDecrementGrowth,
                increment: onIncrementGrowth
            )

            // Expected Annual Yield Row
            inputRow(
                title: expectedAnnualYieldTitleText,
                value: expectedAnnualYieldValueText,
                decrement: onDecrementAnnualYield,
                increment: onIncrementAnnualYield
            )

            // Projected return text
            VStack(spacing: 4) {
                HStack {
                    Text(projectedReturnTitleText)
                        .font(.subheadline)
                        .foregroundColor(Color(.sand2))
                    Spacer()
                }
                HStack {
                    Group {
                        Text(projectedReturnText)
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(Color(.secondaryGreen2))
                            + Text(projectedReturnSuffixText)
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(Color(.sand2))
                    }
                    Spacer()
                }
            }
            .multilineTextAlignment(.center)

            // View Chart button
            Button(action: {
                onViewChart()
            }) {
                HStack {
                    Image("chart-icon")
                    Text(viewChartButtonText)
                }
                .fontWeight(.medium)
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.gray.opacity(0.4), lineWidth: 1)
                )
                .cornerRadius(10)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: 4)
        )
        .padding(.horizontal, 24)
    }

    // MARK: - Input Row Component
    @ViewBuilder
    private func inputRow(
        title: String, value: String, decrement: @escaping () -> Void,
        increment: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.black)

            HStack {
                Button(action: decrement) {
                    Text("–")
                        .foregroundStyle(Color.white)
                        .font(.title2)
                        .fontWeight(.bold)
                        .frame(width: 44, height: 44)
                        .background(Color(.sand7))
                        .cornerRadius(6)
                        .padding(4)
                }

                Spacer()

                Text(value)
                    .font(.headline)
                    .foregroundColor(.black)

                Spacer()

                Button(action: increment) {
                    Text("+")
                        .foregroundStyle(Color.white)
                        .font(.title2)
                        .fontWeight(.bold)
                        .frame(width: 44, height: 44)
                        .background(Color(.sand7))
                        .cornerRadius(6)
                        .padding(4)
                }
            }
            .background(Color(.outline1).opacity(0.1))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
        }
    }
}

struct InvestmentCalculatorPreviewHost: View {
    @State private var initialInvestment: Int = 2000
    @State private var growth: Int = 30
    @State private var annualYield: Double = 5.3

    var body: some View {
        InvestmentCalculatorView(
            titleText: "Investment Calculator",
            initialInvestmentTitleText: "Initial Investment",
            propertyGrowthTitleText: "Property Value Growth (5 Year),",
            expectedAnnualYieldTitleText: "Expected Annual Yield",
            projectedReturnTitleText: "Projected investment return of",
            projectedReturnText: "AED 78,325",
            projectedReturnSuffixText: " in 5 years",
            viewChartButtonText: "View Chart",
            initialInvestmentValueText: "AED \(initialInvestment.formatted())",
            propertyGrowthValueText: "\(growth) %",
            expectedAnnualYieldValueText: String(format: "%.1f %%", annualYield),
            onDecrementInitialInvestment: { if initialInvestment > 0 { initialInvestment -= 100 } },
            onIncrementInitialInvestment: { initialInvestment += 100 },
            onDecrementGrowth: { if growth > 0 { growth -= 1 } },
            onIncrementGrowth: { growth += 1 },
            onDecrementAnnualYield: { if annualYield > 0 { annualYield -= 0.1 } },
            onIncrementAnnualYield: { annualYield += 0.1 },
            onViewChart: { print("View Chart tapped") }
        )
    }
}

#Preview {
    ZStack {
        Color.gray.opacity(0.3).ignoresSafeArea()
        InvestmentCalculatorPreviewHost()
    }
}
