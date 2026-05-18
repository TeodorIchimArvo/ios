//
//  PortfolioViewModel.swift
//  Arvo
//
//  Created by Konrad on 11.11.2025.
//

import Foundation
import SwiftUI
import DesignSystem
import Networking

@MainActor
class PortfolioViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var investments: [PortfolioInvestment] = []
    @Published var kycStatus: KYCStatus?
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
    @Published var calculatorHoldingPeriod: Double = 3
    @Published var calculatorAnnualYield: Double = 5.3
    @Published var calculatorPropertyGrowth: Double = 10.0

    // MARK: - Computed Properties
    var hasInvestments: Bool {
        !investments.isEmpty
    }

    var isKycVerified: Bool {
        kycStatus == .verified
    }

    var principalGrowthPercentage: Double {
        guard principalInvested > 0 else { return 0 }
        return ((portfolioValue - principalInvested) / principalInvested) * 100
    }

    var calculatorRentalReturn: Double {
        let initial = Double(calculatorInitialInvestment)
        let years = Int(calculatorHoldingPeriod)
        let annualRental = initial * (calculatorAnnualYield / 100.0)
        return annualRental * Double(years)
    }

    var calculatorValueGrowth: Double {
        let initial = Double(calculatorInitialInvestment)
        let years = Int(calculatorHoldingPeriod)
        let growthMultiplier = 1.0 + (calculatorPropertyGrowth / 100.0)
        return initial * (pow(growthMultiplier, Double(years)) - 1.0)
    }

    var projectedTotalReturn: Double {
        calculatorRentalReturn + calculatorValueGrowth
    }

    func recalculate() {
        objectWillChange.send()
    }
    
    // MARK: - Methods
    func loadPortfolio() {
        // TODO: Load from API
        // For now, using mocked data
        let sampleImageURLs = [
            "https://images.unsplash.com/photo-1512453979798-5ea266f8880c?w=400",
            "https://images.unsplash.com/photo-1518684079-3c830dcef090?w=400",
            "https://images.unsplash.com/photo-1582672060674-bc2bd808a8b5?w=400",
            "https://images.unsplash.com/photo-1546412414-e1885259563a?w=400"
        ]

        investments = [
            PortfolioInvestment(
                id: UUID(),
                status: .vacant,
                description: "1 Bed in Canal Front Residences 4, Dubai Water Canal",
                investmentAmount: 125000,
                imageURL: sampleImageURLs[0],
                investmentStrategy: .capitalAppreciation,
                withdrawalSecondsRemaining: 47 * 3600 + 59 * 60 + 12,
                propertyId: UUID(uuidString: "00000000-0000-0000-0000-000000000001")
            ),
            PortfolioInvestment(
                id: UUID(),
                status: .rented,
                description: "1 Bed in Fairways North Tower, The Greens and Views",
                investmentAmount: 85000,
                imageURL: sampleImageURLs[1],
                investmentStrategy: .balanced,
                propertyId: UUID(uuidString: "00000000-0000-0000-0000-000000000002")
            ),
            PortfolioInvestment(
                id: UUID(),
                status: .pendingBankTransfer,
                description: "1 Bed in Fairways North Tower, The Greens and Views",
                investmentAmount: 2000,
                imageURL: sampleImageURLs[2],
                investmentStrategy: .highYield,
                propertyId: UUID(uuidString: "00000000-0000-0000-0000-000000000003")
            ),
            PortfolioInvestment(
                id: UUID(),
                status: .vacant,
                description: "1 Bed in Fairways North Tower, The Greens and Views",
                investmentAmount: 12000,
                imageURL: sampleImageURLs[3],
                investmentStrategy: .capitalAppreciation,
                propertyId: UUID(uuidString: "00000000-0000-0000-0000-000000000004")
            )
        ]

        portfolioValue = 1140000
        principalInvested = 1000000
        expectedAnnualReturn = 5.54
        monthlyRentReceived = 5265
        totalRentReceived = 63180
        totalValueGrowth = 220000
        bricksPoints = 500
        propertiesCount = 12
        occupancyRate = 92
        annualInvestmentLimit = 100000
    }

    func refreshKycStatus(authService: AuthService = .shared) async {
        guard let userId = authService.currentUser?.id else { return }
        do {
            let profile = try await DatabaseService.shared.fetchProfile(userId: userId)
            kycStatus = profile?.kycStatus
        } catch {
            print("⚠️ PortfolioViewModel: failed to load KYC status — \(error.localizedDescription)")
        }
    }

    func loadEmptyState() {
        // Empty state for when user has no investments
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
    
    // MARK: - Calculator Methods (kept for potential future use)

}

// MARK: - Portfolio Investment Model
struct PortfolioInvestment: Identifiable, Hashable {
    let id: UUID
    let status: InvestmentStatus
    let description: String
    let investmentAmount: Double
    let imageURL: String?
    let investmentStrategy: InvestmentStrategy
    /// Seconds remaining in the 48h withdrawal window. nil = not withdrawable.
    let withdrawalSecondsRemaining: Int?
    /// Identifier of the underlying property; used to push PropertyDetailView from this investment.
    let propertyId: UUID?

    init(
        id: UUID,
        status: InvestmentStatus,
        description: String,
        investmentAmount: Double,
        imageURL: String? = nil,
        investmentStrategy: InvestmentStrategy = .balanced,
        withdrawalSecondsRemaining: Int? = nil,
        propertyId: UUID? = nil
    ) {
        self.id = id
        self.status = status
        self.description = description
        self.investmentAmount = investmentAmount
        self.imageURL = imageURL
        self.investmentStrategy = investmentStrategy
        self.withdrawalSecondsRemaining = withdrawalSecondsRemaining
        self.propertyId = propertyId
    }

    var canWithdraw: Bool { (withdrawalSecondsRemaining ?? 0) > 0 }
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
    
    var foregroundColor: Color {
        switch self {
        case .vacant:
            return .buttonDarkGray
        case .rented:
            return .filterGreen
        case .pendingBankTransfer:
            return .buttonDarkGray
        }
    }
    
    var backgroundColor: Color {
        switch self {
        case .vacant:
            return Color.backgroundLightGray
        case .rented:
            return Color.secondaryGreen4
        case .pendingBankTransfer:
            return Color.backgroundLightGray
        }
    }
    
    // Keep for backwards compatibility
    var color: Color {
        foregroundColor
    }
}

