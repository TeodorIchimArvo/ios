//
//  CartItem.swift
//  Arvo
//
//  Created by Farid Shabonov on 20.01.2025.
//

import Foundation
import DesignSystem

struct CartItem: Identifiable, Hashable {
    let id: UUID
    let propertyId: UUID
    let propertyName: String
    let propertyImageURL: String?  // First image URL or nil
    let propertyImageName: String?  // Fallback to image name if URL not available
    let investmentAmount: Double
    let annualIncome: Double  // Calculated based on investment amount and yield
    let bricksPoints: Int  // Calculated based on investment amount
    let investmentStrategy: InvestmentStrategy  // For leaf icon display
    let annualYield: Double  // Store yield for recalculation
    
    // Computed properties
    var formattedInvestmentAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "AED"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: investmentAmount)) ?? "AED \(Int(investmentAmount))"
    }
    
    var formattedAnnualIncome: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = "AED"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: annualIncome)) ?? "AED \(Int(annualIncome))"
    }
    
    init(
        propertyId: UUID,
        propertyName: String,
        propertyImageURL: String?,
        propertyImageName: String? = nil,
        investmentAmount: Double,
        annualIncome: Double,
        bricksPoints: Int,
        investmentStrategy: InvestmentStrategy,
        annualYield: Double
    ) {
        self.id = UUID()
        self.propertyId = propertyId
        self.propertyName = propertyName
        self.propertyImageURL = propertyImageURL
        self.propertyImageName = propertyImageName
        self.investmentAmount = investmentAmount
        self.annualIncome = annualIncome
        self.bricksPoints = bricksPoints
        self.investmentStrategy = investmentStrategy
        self.annualYield = annualYield
    }
    
    // Hashable conformance
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: CartItem, rhs: CartItem) -> Bool {
        lhs.id == rhs.id
    }
}

