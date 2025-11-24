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
    @Binding var showChart: Bool
    
    var body: some View {
        InvestmentCalculatorView(
            titleText: "Investment Calculator",
            initialInvestmentTitleText: "Initial Investment",
            propertyGrowthTitleText: "Property Value Growth (5 Year),",
            expectedAnnualYieldTitleText: "Expected Annual Return",
            projectedReturnTitleText: "Projected Total Return of",
            projectedReturnText: formatCurrency(viewModel.projectedTotalReturn, useAED: true),
            projectedReturnSuffixText: " in 5 years",
            viewChartButtonText: "View Chart",
            initialInvestmentValueText: formatCurrency(Double(viewModel.calculatorInitialInvestment), useAED: true),
            propertyGrowthValueText: "\(viewModel.calculatorPropertyGrowth) %",
            expectedAnnualYieldValueText: String(format: "%.1f %%", viewModel.calculatorAnnualYield),
            onDecrementInitialInvestment: {
                viewModel.decrementInitialInvestment()
            },
            onIncrementInitialInvestment: {
                viewModel.incrementInitialInvestment()
            },
            onDecrementGrowth: {
                viewModel.decrementPropertyGrowth()
            },
            onIncrementGrowth: {
                viewModel.incrementPropertyGrowth()
            },
            onDecrementAnnualYield: {
                viewModel.decrementAnnualYield()
            },
            onIncrementAnnualYield: {
                viewModel.incrementAnnualYield()
            },
            onViewChart: {
                showCalculator = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    showChart = true
                }
            }
        )
        .presentationDetents([.height(520)])
        .presentationDragIndicator(.visible)
    }
    
    private func formatCurrency(_ value: Double, useAED: Bool = false) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        let formatted = formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
        return useAED ? "AED \(formatted)" : "Đ \(formatted)"
    }
}

