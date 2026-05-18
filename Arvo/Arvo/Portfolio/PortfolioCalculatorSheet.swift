//
//  PortfolioCalculatorSheet.swift
//  Arvo
//

import SwiftUI
import DesignSystem

struct PortfolioCalculatorSheet: View {
    @ObservedObject var viewModel: PortfolioViewModel
    @Binding var showCalculator: Bool

    private let minimumHoldingYears: Double = 1
    private let maximumHoldingYears: Double = 5

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            header

            initialInvestmentSection
            holdingPeriodSection
            returnPercentagesSection
            totalROISection
            disclaimerFooter

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.top, 24)
        .padding(.bottom, 16)
        .background(Color.uiBackground)
        .presentationDetents([.height(560)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Color.uiBackground)
    }

    // MARK: - Header
    private var header: some View {
        Text("Calculator")
            .font(.blinkerBold(size: 22))
            .foregroundColor(.textVeryDarkGray)
    }

    // MARK: - Initial Investment
    private var initialInvestmentSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionLabel("Initial Investment")

            HStack(spacing: 8) {
                Image.arvoLogo
                    .resizable()
                    .frame(width: 18, height: 19)

                TextField("", value: Binding(
                    get: { viewModel.calculatorInitialInvestment },
                    set: { newValue in
                        viewModel.calculatorInitialInvestment = max(0, min(10_000_000, newValue))
                        viewModel.recalculate()
                    }
                ), format: .number)
                    .keyboardType(.numberPad)
                    .font(.blinkerSemiBold(size: 18))
                    .foregroundColor(.textVeryDarkGray)
            }
            .padding(.horizontal, 12)
            .frame(height: 44)
            .background(Color.white)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.cardOutlineBright, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    // MARK: - Holding Period
    private var holdingPeriodSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center) {
                sectionLabel("Holding Period")
                Spacer()
                Text("\(holdingYears) \(holdingYears == 1 ? "year" : "years")")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(.textVeryDarkGray)
            }

            Slider(
                value: Binding(
                    get: { viewModel.calculatorHoldingPeriod },
                    set: { newValue in
                        viewModel.calculatorHoldingPeriod = newValue.rounded()
                        viewModel.recalculate()
                    }
                ),
                in: minimumHoldingYears...maximumHoldingYears,
                step: 1
            )
            .tint(.secondaryGreen2)

            HStack {
                Text("\(Int(minimumHoldingYears)) year")
                    .font(.blinker(size: 12))
                    .foregroundColor(.sand5)
                Spacer()
                Text("\(Int(maximumHoldingYears)) years")
                    .font(.blinker(size: 12))
                    .foregroundColor(.sand5)
            }
        }
    }

    // MARK: - Return Percentages
    private var returnPercentagesSection: some View {
        HStack(spacing: 12) {
            returnField(
                label: "Net Rental Return (%)",
                percent: viewModel.calculatorAnnualYield,
                amount: rentalAmount
            )
            returnField(
                label: "Value Growth (%)",
                percent: viewModel.calculatorPropertyGrowth,
                amount: valueGrowthAmount
            )
        }
    }

    private func returnField(label: String, percent: Double, amount: Double) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionLabel(label)

            HStack(spacing: 6) {
                Text(formatPercent(percent))
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(.textVeryDarkGray)

                Text("~")
                    .font(.blinker(size: 14))
                    .foregroundColor(.sand5)

                Image.arvoLogo
                    .resizable()
                    .frame(width: 12, height: 13)
                    .opacity(0.6)

                Text(formatDecimal(amount))
                    .font(.blinker(size: 14))
                    .foregroundColor(.sand5)
            }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 44)
            .background(Color.white)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.cardOutlineBright, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    // MARK: - Total ROI
    private var totalROISection: some View {
        HStack {
            Text("Total ROI for \(holdingYears) years")
                .font(.blinkerSemiBold(size: 16))
                .foregroundColor(.textVeryDarkGray)

            Spacer()

            HStack(spacing: 6) {
                Image.arvoLogo
                    .resizable()
                    .frame(width: 16, height: 17)
                Text(formatDecimal(totalROI))
                    .font(.blinkerBold(size: 22))
                    .foregroundColor(.secondaryGreen2)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .background(Color.white)
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.cardOutlineBright, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    // MARK: - Disclaimer
    private var disclaimerFooter: some View {
        HStack(spacing: 8) {
            Image(systemName: "doc.text")
                .font(.system(size: 12))
                .foregroundColor(.sand5)
            Text("Above figures are approximates and not guaranteed")
                .font(.blinker(size: 12))
                .foregroundColor(.sand5)
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.cardFillMedium)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    // MARK: - Shared label
    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(.blinker(size: 14))
            .foregroundColor(.textVeryDarkGray)
    }

    // MARK: - Derived
    private var holdingYears: Int { Int(viewModel.calculatorHoldingPeriod) }

    private var rentalAmount: Double {
        Double(viewModel.calculatorInitialInvestment) * (viewModel.calculatorAnnualYield / 100.0) * Double(holdingYears)
    }

    private var valueGrowthAmount: Double {
        let initial = Double(viewModel.calculatorInitialInvestment)
        let growthMultiplier = 1.0 + (viewModel.calculatorPropertyGrowth / 100.0)
        return initial * (pow(growthMultiplier, Double(holdingYears)) - 1.0)
    }

    private var totalROI: Double { rentalAmount + valueGrowthAmount }

    // MARK: - Formatting
    private func formatPercent(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 1
        let s = formatter.string(from: NSNumber(value: value)) ?? "\(value)"
        return "\(s) %"
    }

    private func formatDecimal(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
    }
}
