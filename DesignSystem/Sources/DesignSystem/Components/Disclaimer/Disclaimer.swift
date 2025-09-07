//
//  Disclaimer.swift
//  DesignSystem
//
//  Created by Konrad on 01.09.2025.
//

import SwiftUI

// MARK: - Disclaimer Component
public struct Disclaimer: View {
    private let title: String
    private let mainValue: String
    private let subtitle: String
    private let backgroundColor: Color
    private let titleColor: Color
    private let valueColor: Color
    private let subtitleColor: Color
    
    public init(
        title: String,
        mainValue: String,
        subtitle: String,
        backgroundColor: Color,
        titleColor: Color,
        valueColor: Color,
        subtitleColor: Color
    ) {
        self.title = title
        self.mainValue = mainValue
        self.subtitle = subtitle
        self.backgroundColor = backgroundColor
        self.titleColor = titleColor
        self.valueColor = valueColor
        self.subtitleColor = subtitleColor
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Title text
            Text(title)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(titleColor)
                .multilineTextAlignment(.leading)
            
            // Main value (prominent)
            Text(mainValue)
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(valueColor)
                .multilineTextAlignment(.leading)
            
            // Subtitle text
            Text(subtitle)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(subtitleColor)
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(backgroundColor)
        .cornerRadius(12)
    }
}

// MARK: - Preview
struct Disclaimer_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 24) {
            // Financial projection disclaimer (matches image exactly)
            Disclaimer(
                title: "After 10 years, you could have a portfolio worth",
                mainValue: "AED 2,300,375",
                subtitle: "with a monthly income of AED 11,212",
                backgroundColor: Color(.uiBackground),
                titleColor: Color(.sand5),
                valueColor: Color(.secondaryGreen2),
                subtitleColor: Color(.sand5)
            )
            
            // Different content example
            Disclaimer(
                title: "Your estimated retirement savings",
                mainValue: "$1,500,000",
                subtitle: "Based on current contribution rate",
                backgroundColor: Color(.uiBackground),
                titleColor: Color(.sand5),
                valueColor: Color(.secondaryGreen2),
                subtitleColor: Color(.sand5)
            )
            
            // Longer content example
            Disclaimer(
                title: "Based on your current investment strategy and market conditions, your projected portfolio value after 15 years could reach",
                mainValue: "AED 5,750,000",
                subtitle: "This projection assumes a 7% annual return and monthly contributions of AED 5,000",
                backgroundColor: Color(.uiBackground),
                titleColor: Color(.sand5),
                valueColor: Color(.secondaryGreen2),
                subtitleColor: Color(.sand5)
            )
            
            // Different styling
            Disclaimer(
                title: "Risk Assessment",
                mainValue: "Moderate Risk",
                subtitle: "Suitable for balanced growth strategy",
                backgroundColor: Color(.filterLightTeal),
                titleColor: Color(.sand5),
                valueColor: Color(.filterTeal),
                subtitleColor: Color(.sand5)
            )
            
            // Warning style
            Disclaimer(
                title: "Important Notice",
                mainValue: "Market Volatility Expected",
                subtitle: "Past performance does not guarantee future results",
                backgroundColor: Color(.uiBackground),
                titleColor: Color(.sand5),
                valueColor: Color(.destructiveRed),
                subtitleColor: Color(.sand5)
            )
        }
        .padding()
        .background(Color(.secondaryGray))
        .previewLayout(.sizeThatFits)
    }
}