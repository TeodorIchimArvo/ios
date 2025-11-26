//
//  InvestmentAmountStepView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

typealias InvestmentSlider = DesignSystem.Slider

struct InvestmentAmountStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var investmentAmount: Double = 500
    
    var body: some View {
        VStack(spacing: 20) {
            // Monthly investment amount display with question
            VStack(alignment: .leading, spacing: 16) {
                // Question text
                Text("How much do you plan to invest per month?")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(.darkGray)
                
                // Investment amount display
                Text("Up to AED \(Int(investmentAmount).formatted())")
                    .font(.blinkerBold(size: 20))
                    .foregroundColor(.black)
                
                // Slider using DesignSystem component
                InvestmentSlider(
                    value: $investmentAmount,
                    question: nil,
                    valueFormatter: nil,
                    minValue: 500,
                    maxValue: 350000,
                    step: 500,
                    style: .primary
                )
            }
            
            // Investment projection
            investmentProjectionCard
            
            // Error message
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundColor(Color.primaryOrange)
                    .padding(.top, 8)
            }
        }
        .onAppear {
            // Set initial value to match displayed value so user can continue without scrolling
            if viewModel.userData.monthlyInvestmentAmount.isEmpty {
                viewModel.updateUserData(\.monthlyInvestmentAmount, value: "\(Int(investmentAmount))")
            } else {
                // If there's an existing value, use it
                if let existingValue = Double(viewModel.userData.monthlyInvestmentAmount) {
                    investmentAmount = existingValue
                }
            }
        }
        .onChange(of: investmentAmount) { _, newValue in
            viewModel.updateUserData(\.monthlyInvestmentAmount, value: "\(Int(newValue))")
        }
    }
    
    private var investmentProjectionCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("After 10 years, you could have a portfolio worth")
                .font(.blinker(size: 14))
                .foregroundColor(.darkGray)
                .multilineTextAlignment(.leading)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
            
            Text("AED \(projectedPortfolioValue.formatted())")
                .font(.blinkerBold(size: 24))
                .foregroundColor(Color.secondaryGreen2)
            
            Text("with a monthly income of AED \(projectedMonthlyIncome.formatted())")
                .font(.blinker(size: 14))
                .foregroundColor(.darkGray)
                .multilineTextAlignment(.leading)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cardBackgroundLight)
        .cornerRadius(12)
    }
    
    private var projectedPortfolioValue: Int {
        // Simple calculation: monthly investment * 12 months * 10 years * 1.1 (10% annual return)
        let annualInvestment = Int(investmentAmount) * 12
        let totalInvestment = annualInvestment * 10
        let returns = Int(Double(totalInvestment) * 0.1) // Simplified 10% return
        return totalInvestment + returns
    }
    
    private var projectedMonthlyIncome: Int {
        // Simple calculation: 5% of portfolio value annually / 12 months
        return Int(Double(projectedPortfolioValue) * 0.05 / 12)
    }
}
