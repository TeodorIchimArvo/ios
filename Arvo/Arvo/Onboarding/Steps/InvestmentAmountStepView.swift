//
//  InvestmentAmountStepView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

struct InvestmentAmountStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var investmentAmount: Double = 10000
    
    var body: some View {
        VStack(spacing: 20) {
            // Monthly investment question
            VStack(alignment: .leading, spacing: 12) {
                Text("How much do you plan to invest per month?")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                Text("Up to AED \(Int(investmentAmount).formatted())")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.black)
                
                // Slider
                Slider(
                    value: $investmentAmount,
                    in: 1000...50000,
                    step: 1000
                ) {
                    Text("Investment Amount")
                } minimumValueLabel: {
                    Text("AED 1K")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                } maximumValueLabel: {
                    Text("AED 50K")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                }
                .accentColor(Color.primaryOrange)
            }
            
            // Investment projection
            investmentProjectionCard
            
            // Error message
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.system(size: 14, weight: .medium))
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
        VStack(spacing: 12) {
            Text("After 10 years, you could have a portfolio worth")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.black)
                .multilineTextAlignment(.center)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
            
            Text("AED \(projectedPortfolioValue.formatted())")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.green)
            
            Text("with a monthly income of AED \(projectedMonthlyIncome.formatted())")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.black)
                .multilineTextAlignment(.center)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .background(Color.gray.opacity(0.05))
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
