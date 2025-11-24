//
//  PortfolioChartSheet.swift
//  Arvo
//
//  Created by Konrad on 11.11.2025.
//

import SwiftUI
import DesignSystem

struct PortfolioChartSheet: View {
    @ObservedObject var viewModel: PortfolioViewModel
    
    var body: some View {
        InvestmentCalculatorChartView(
            titleText: "Investment Calculator",
            projectedReturnTitleText: "Projected Total Return of",
            projectedReturnText: formatCurrency(viewModel.projectedTotalReturn, useAED: true),
            projectedReturnSuffixText: " in 5 years",
            closeButtonText: "Close Chart",
            xAxisTitle: "Year",
            yAxisTitle: "Amount",
            yAxisValueFormatter: { value in
                "$\(Int(value / 1000))K"
            },
            investments: viewModel.calculatorChartData
        )
        .presentationDetents([.height(550)])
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

