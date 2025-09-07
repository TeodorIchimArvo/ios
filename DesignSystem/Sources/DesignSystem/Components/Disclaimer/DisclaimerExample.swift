//
//  DisclaimerExample.swift
//  DesignSystem
//
//  Created by Konrad on 01.09.2025.
//

import SwiftUI

public struct DisclaimerExample: View {
    public init() {}
    
    public var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Financial Projections
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Financial Projections")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        Disclaimer(
                            title: "After 10 years, you could have a portfolio worth",
                            mainValue: "AED 2,300,375",
                            subtitle: "with a monthly income of AED 11,212",
                            backgroundColor: Color(.uiBackground),
                            titleColor: Color(.sand5),
                            valueColor: Color(.secondaryGreen2),
                            subtitleColor: Color(.sand5)
                        )
                        
                        Disclaimer(
                            title: "Your estimated retirement savings",
                            mainValue: "$1,500,000",
                            subtitle: "Based on current contribution rate",
                            backgroundColor: Color(.uiBackground),
                            titleColor: Color(.sand5),
                            valueColor: Color(.secondaryGreen2),
                            subtitleColor: Color(.sand5)
                        )
                        
                        Disclaimer(
                            title: "Projected annual returns",
                            mainValue: "8.5%",
                            subtitle: "Based on historical market performance",
                            backgroundColor: Color(.uiBackground),
                            titleColor: Color(.sand5),
                            valueColor: Color(.secondaryGreen2),
                            subtitleColor: Color(.sand5)
                        )
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    
                    // Investment Insights
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Investment Insights")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        Disclaimer(
                            title: "Your risk profile",
                            mainValue: "Conservative",
                            subtitle: "Suitable for low-risk investment strategies",
                            backgroundColor: Color(.filterLightTeal),
                            titleColor: Color(.sand5),
                            valueColor: Color(.filterTeal),
                            subtitleColor: Color(.sand5)
                        )
                        
                        Disclaimer(
                            title: "Recommended asset allocation",
                            mainValue: "60% Stocks, 40% Bonds",
                            subtitle: "Based on your risk tolerance and time horizon",
                            backgroundColor: Color(.filterLightGreen),
                            titleColor: Color(.sand5),
                            valueColor: Color(.filterGreen),
                            subtitleColor: Color(.sand5)
                        )
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    
                    // Market Information
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Market Information")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        Disclaimer(
                            title: "Current market status",
                            mainValue: "Bull Market",
                            subtitle: "S&P 500 up 12% year-to-date",
                            backgroundColor: Color(.filterLightGreen),
                            titleColor: Color(.sand5),
                            valueColor: Color(.filterGreen),
                            subtitleColor: Color(.sand5)
                        )
                        
                        Disclaimer(
                            title: "Market volatility index",
                            mainValue: "Low Volatility",
                            subtitle: "VIX currently at 15.2",
                            backgroundColor: Color(.filterLightTeal),
                            titleColor: Color(.sand5),
                            valueColor: Color(.filterTeal),
                            subtitleColor: Color(.sand5)
                        )
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    
                    // Warnings and Notices
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Warnings and Notices")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        Disclaimer(
                            title: "Important Notice",
                            mainValue: "Market Volatility Expected",
                            subtitle: "Past performance does not guarantee future results",
                            backgroundColor: Color(.uiBackground),
                            titleColor: Color(.sand5),
                            valueColor: Color(.destructiveRed),
                            subtitleColor: Color(.sand5)
                        )
                        
                        Disclaimer(
                            title: "Investment Risk Warning",
                            mainValue: "High Risk Investment",
                            subtitle: "You may lose some or all of your invested capital",
                            backgroundColor: Color(.uiBackground),
                            titleColor: Color(.sand5),
                            valueColor: Color(.destructiveRed),
                            subtitleColor: Color(.sand5)
                        )
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    
                    // Long Content Examples (Flexible Height)
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Flexible Height Examples")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        Disclaimer(
                            title: "Based on your current investment strategy, market conditions, and historical performance data, your projected portfolio value after 15 years could reach",
                            mainValue: "AED 5,750,000",
                            subtitle: "This projection assumes a 7% annual return, monthly contributions of AED 5,000, and accounts for inflation and market volatility",
                            backgroundColor: Color(.uiBackground),
                            titleColor: Color(.sand5),
                            valueColor: Color(.secondaryGreen2),
                            subtitleColor: Color(.sand5)
                        )
                        
                        Disclaimer(
                            title: "Comprehensive analysis of your investment portfolio indicates",
                            mainValue: "Strong Performance Potential",
                            subtitle: "Your diversified portfolio across stocks, bonds, and alternative investments shows excellent risk-adjusted returns with moderate volatility",
                            backgroundColor: Color(.filterLightTeal),
                            titleColor: Color(.sand5),
                            valueColor: Color(.filterTeal),
                            subtitleColor: Color(.sand5)
                        )
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                }
                .padding()
            }
            .background(Color(.secondaryGray))
            .navigationTitle("Disclaimer Examples")
        }
    }
}

// MARK: - Preview
struct DisclaimerExample_Previews: PreviewProvider {
    static var previews: some View {
        DisclaimerExample()
    }
}