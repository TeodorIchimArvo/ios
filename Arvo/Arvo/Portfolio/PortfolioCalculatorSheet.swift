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

    var body: some View {
        InvestmentCalculatorView(
            titleText: "Calculator",
            initialInvestmentTitleText: "Initial Investment",
            holdingPeriodTitleText: "Holding Period",
            holdingPeriodMinLabel: "1 year",
            holdingPeriodMaxLabel: "5 years",
            holdingPeriodSuffix: "years",
            rentalReturnTitleText: "Rental Return",
            rentalReturnValueText: formatDecimal(viewModel.calculatorRentalReturn),
            valueGrowthTitleText: "Value Growth",
            valueGrowthValueText: formatDecimal(viewModel.calculatorValueGrowth),
            totalReturnTitleText: "Total Return on Investment",
            totalReturnValueText: formatDecimal(viewModel.projectedTotalReturn),
            disclaimerText: "Above figures are approximates and not guaranteed",
            initialInvestmentValue: Binding(
                get: { Double(viewModel.calculatorInitialInvestment) },
                set: { viewModel.calculatorInitialInvestment = Int($0) }
            ),
            holdingPeriodValue: $viewModel.calculatorHoldingPeriod,
            onInvestmentChanged: { _ in viewModel.recalculate() },
            onHoldingPeriodChanged: { _ in viewModel.recalculate() }
        )
        .presentationDetents([.height(520)])
        .presentationDragIndicator(.hidden)
        .presentationBackground(Color.uiBackground)
    }

    private func formatDecimal(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
    }
}
