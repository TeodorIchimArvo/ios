//
//  PortfolioViewModel.swift
//  Arvo
//
//  Created by Konrad on 11.11.2025.
//

import Foundation
import SwiftUI
import DesignSystem

@MainActor
class PortfolioViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var investments: [PortfolioInvestment] = []
    @Published var portfolioValue: Double = 0
    @Published var principalInvested: Double = 0
    @Published var expectedAnnualReturn: Double = 0
    @Published var monthlyRentReceived: Double = 0
    @Published var totalRentReceived: Double = 0
    @Published var totalValueGrowth: Double = 0
    @Published var bricksPoints: Int = 0
    @Published var propertiesCount: Int = 0
    @Published var occupancyRate: Double = 0
    @Published var annualInvestmentLimit: Double = 0
    
    // Calculator state
    @Published var calculatorInitialInvestment: Int = 2000
    @Published var calculatorPropertyGrowth: Int = 30
    @Published var calculatorAnnualYield: Double = 5.3
    
    // MARK: - Computed Properties
    var hasInvestments: Bool {
        !investments.isEmpty
    }
    
    var principalGrowthPercentage: Double {
        guard principalInvested > 0 else { return 0 }
        return ((portfolioValue - principalInvested) / principalInvested) * 100
    }
    
    var projectedTotalReturn: Double {
        let initial = Double(calculatorInitialInvestment)
        let growthRate = Double(calculatorPropertyGrowth) / 100.0
        let annualYield = calculatorAnnualYield / 100.0
        
        // Calculate compound growth over 5 years
        var total = initial
        for _ in 1...5 {
            total = total * (1 + annualYield) + (total * growthRate / 5.0)
        }
        
        return total - initial
    }
    
    var calculatorChartData: [InvestmentData] {
        let initial = Double(calculatorInitialInvestment)
        let growthRate = Double(calculatorPropertyGrowth) / 100.0
        let annualYield = calculatorAnnualYield / 100.0
        
        var data: [InvestmentData] = []
        
        for (index, year) in (2025...2029).enumerated() {
            let yearNumber = index + 1
            
            // Calculate annual return (rent income) - increases slightly each year
            let baseReturn = initial * annualYield
            let yearReturn = baseReturn * (1.0 + Double(yearNumber) * 0.02) // Slight increase each year
            
            // Calculate growth portion for this year
            let growthPortion = initial * growthRate / 5.0
            
            // Total return accumulated up to this year
            let accumulatedReturn = yearReturn * Double(yearNumber) + growthPortion * Double(yearNumber)
            
            data.append(InvestmentData(
                year: year,
                invested: yearReturn,  // Green part - return for this year
                projected: accumulatedReturn  // Total accumulated return
            ))
        }
        
        return data
    }
    
    // MARK: - Methods
    func loadPortfolio() {
        // TODO: Load from API
        // For now, using empty state
        investments = []
        portfolioValue = 0
        principalInvested = 0
        expectedAnnualReturn = 0
        monthlyRentReceived = 0
        totalRentReceived = 0
        totalValueGrowth = 0
        bricksPoints = 0
        propertiesCount = 0
        occupancyRate = 0
        annualInvestmentLimit = 100000
    }
    
    func loadSampleData() {
        // Sample data matching the screenshot
        investments = [
            PortfolioInvestment(
                id: UUID(),
                status: .vacant,
                description: "1 Bed in Canal Front Residences 4, Dubai Water Canal",
                investmentAmount: 125000
            ),
            PortfolioInvestment(
                id: UUID(),
                status: .rented,
                description: "1 Bed in Fairways North Tower, The Greens and Views",
                investmentAmount: 85000
            ),
            PortfolioInvestment(
                id: UUID(),
                status: .pendingBankTransfer,
                description: "1 Bed in Fairways North Tower, The Greens and Views",
                investmentAmount: 2000
            ),
            PortfolioInvestment(
                id: UUID(),
                status: .vacant,
                description: "1 Bed in Fairways North Tower, The Greens and Views",
                investmentAmount: 12000
            )
        ]
        
        portfolioValue = 1140000
        principalInvested = 1000000
        expectedAnnualReturn = 5.54
        monthlyRentReceived = 5265
        totalRentReceived = 63180
        totalValueGrowth = 220000
        bricksPoints = 0
        propertiesCount = 12
        occupancyRate = 92
        annualInvestmentLimit = 100000
    }
    
    // MARK: - Calculator Methods
    func decrementInitialInvestment() {
        if calculatorInitialInvestment > 0 {
            calculatorInitialInvestment = max(0, calculatorInitialInvestment - 100)
        }
    }
    
    func incrementInitialInvestment() {
        calculatorInitialInvestment += 100
    }
    
    func decrementPropertyGrowth() {
        if calculatorPropertyGrowth > 0 {
            calculatorPropertyGrowth -= 1
        }
    }
    
    func incrementPropertyGrowth() {
        calculatorPropertyGrowth += 1
    }
    
    func decrementAnnualYield() {
        if calculatorAnnualYield > 0.1 {
            calculatorAnnualYield = max(0, calculatorAnnualYield - 0.1)
        }
    }
    
    func incrementAnnualYield() {
        calculatorAnnualYield += 0.1
    }
}

// MARK: - Portfolio Investment Model
struct PortfolioInvestment: Identifiable {
    let id: UUID
    let status: InvestmentStatus
    let description: String
    let investmentAmount: Double
}

enum InvestmentStatus: String {
    case vacant = "Vacant"
    case rented = "Rented"
    case pendingBankTransfer = "Pending Bank Transfer"
    
    var iconName: String {
        switch self {
        case .vacant:
            return "key.fill"
        case .rented:
            return "checkmark.circle.fill"
        case .pendingBankTransfer:
            return "clock.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .vacant:
            return .gray
        case .rented:
            return .green
        case .pendingBankTransfer:
            return .gray
        }
    }
}

