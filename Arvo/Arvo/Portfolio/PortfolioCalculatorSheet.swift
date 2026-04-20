//
//  PortfolioCalculatorSheet.swift
//  Arvo
//
//  Created by Konrad on 11.11.2025.
//

import SwiftUI
import DesignSystem

struct PortfolioCalculatorSheet: View {
    @ObservedObject var viewModel: PortfolioViewModel
    @Binding var showCalculator: Bool
    @State private var showChart: Bool = false

    private let holdingYears: Int = 5

    var body: some View {
        VStack(spacing: 0) {
            header

            VStack(spacing: 16) {
                stepperRow(
                    title: "Initial Investment",
                    valueText: formatCurrency(Double(viewModel.calculatorInitialInvestment)),
                    onDecrement: { adjustInitialInvestment(by: -500) },
                    onIncrement: { adjustInitialInvestment(by: 500) }
                )

                stepperRow(
                    title: "Annual Property Value Growth",
                    valueText: formatPercent(viewModel.calculatorPropertyGrowth),
                    onDecrement: { adjustPropertyGrowth(by: -1) },
                    onIncrement: { adjustPropertyGrowth(by: 1) }
                )

                stepperRow(
                    title: "Net Rental Return",
                    valueText: formatPercent(viewModel.calculatorAnnualYield),
                    onDecrement: { adjustAnnualYield(by: -0.1) },
                    onIncrement: { adjustAnnualYield(by: 0.1) }
                )

                projectedReturnView

                PrimaryButton(
                    title: showChart ? "Hide Chart" : "View Chart",
                    style: .secondary,
                    widthMode: .fullWidth,
                    action: { withAnimation { showChart.toggle() } }
                )

                if showChart {
                    chartPlaceholder
                        .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)

            Spacer(minLength: 0)
        }
        .background(Color.uiBackground)
        .presentationDetents(showChart ? [.large] : [.height(560)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Color.uiBackground)
    }

    // MARK: - Header
    private var header: some View {
        HStack {
            Text("Investment Calculator")
                .font(.blinkerSemiBold(size: 24))
                .foregroundColor(.textVeryDarkGray)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
    }

    // MARK: - Stepper row
    private func stepperRow(
        title: String,
        valueText: String,
        onDecrement: @escaping () -> Void,
        onIncrement: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.blinker(size: 14))
                .foregroundColor(.textVeryDarkGray)

            HStack(spacing: 8) {
                stepperButton(systemIcon: "minus", action: onDecrement)

                Text(valueText)
                    .font(.blinkerSemiBold(size: 18))
                    .foregroundColor(.textVeryDarkGray)
                    .frame(maxWidth: .infinity)
                    .frame(height: 44)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8).stroke(Color.cardOutlineBright, lineWidth: 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                stepperButton(systemIcon: "plus", action: onIncrement)
            }
        }
    }

    private func stepperButton(systemIcon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemIcon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.textVeryDarkGray)
                .frame(width: 44, height: 44)
                .background(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 8).stroke(Color.cardOutlineBright, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    // MARK: - Projected Return
    private var projectedReturnView: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text("Projected Total Return of")
                .font(.blinker(size: 14))
                .foregroundColor(.textVeryDarkGray)
            Text("AED \(formatNumber(projectedReturnAED))")
                .font(.blinkerSemiBold(size: 20))
                .foregroundColor(.secondaryGreen2)
            Text("in \(holdingYears) years")
                .font(.blinker(size: 14))
                .foregroundColor(.textVeryDarkGray)
            Spacer()
        }
    }

    // MARK: - Chart placeholder
    private var chartPlaceholder: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Projected value over \(holdingYears) years")
                .font(.blinkerSemiBold(size: 14))
                .foregroundColor(.textDarkBrownGray)

            GeometryReader { geo in
                let width = geo.size.width
                let height: CGFloat = 120
                ZStack(alignment: .bottomLeading) {
                    ForEach(0..<holdingYears, id: \.self) { idx in
                        let barWidth = (width - CGFloat(holdingYears - 1) * 8) / CGFloat(holdingYears)
                        let ratio = CGFloat(idx + 1) / CGFloat(holdingYears)
                        Rectangle()
                            .fill(Color.primaryOrange.opacity(0.85))
                            .frame(width: barWidth, height: height * ratio)
                            .offset(x: CGFloat(idx) * (barWidth + 8), y: 0)
                    }
                }
                .frame(height: height)
                .frame(maxWidth: .infinity, alignment: .bottomLeading)
            }
            .frame(height: 120)
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12).stroke(Color.sand8, lineWidth: 1)
        )
    }

    // MARK: - Derived values
    private var projectedReturnAED: Double {
        let initial = Double(viewModel.calculatorInitialInvestment)
        let years = holdingYears
        let rental = initial * (viewModel.calculatorAnnualYield / 100.0) * Double(years)
        let growthMultiplier = 1.0 + (viewModel.calculatorPropertyGrowth / 100.0)
        let valueGrowth = initial * (pow(growthMultiplier, Double(years)) - 1.0)
        return rental + valueGrowth
    }

    // MARK: - Adjustments
    private func adjustInitialInvestment(by delta: Int) {
        let next = viewModel.calculatorInitialInvestment + delta
        viewModel.calculatorInitialInvestment = max(500, min(1_000_000, next))
        viewModel.recalculate()
    }

    private func adjustPropertyGrowth(by delta: Double) {
        let next = viewModel.calculatorPropertyGrowth + delta
        viewModel.calculatorPropertyGrowth = max(0, min(100, next))
        viewModel.recalculate()
    }

    private func adjustAnnualYield(by delta: Double) {
        let next = (viewModel.calculatorAnnualYield + delta).rounded(toPlaces: 1)
        viewModel.calculatorAnnualYield = max(0, min(100, next))
        viewModel.recalculate()
    }

    // MARK: - Formatting
    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        let s = formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
        return "AED \(s)"
    }

    private func formatPercent(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 1
        let s = formatter.string(from: NSNumber(value: value)) ?? "\(value)"
        return "\(s) %"
    }

    private func formatNumber(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
    }
}

private extension Double {
    func rounded(toPlaces places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
}
