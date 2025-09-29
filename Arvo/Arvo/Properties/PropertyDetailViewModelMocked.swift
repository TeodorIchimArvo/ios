//
//  PropertyDetailViewModelMocked.swift
//  Arvo
//
//  Created by Farid Shabonov on 14.09.2025.
//

import DesignSystem
import Foundation
import SwiftUI

// MARK: - Property Detail View Model Mocked
class PropertyDetailViewModelMocked: PropertyDetailViewModelProtocol {

    // MARK: - Published Properties
    @Published var property: PropertyDetailsModel?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var showShareSheet: Bool = false
    @Published var showMapPopup: Bool = false
    @Published var selectedImageIndex: Int = 0

    // MARK: - Private Properties
    private var propertyId: UUID?

    // MARK: - Initialization
    init(propertyId: UUID? = nil) {
        self.propertyId = propertyId
        if let propertyId = propertyId {
            loadProperty(by: propertyId)
        }
    }

    // MARK: - Methods
    func loadProperty(from cardModel: PropertyCardModel) {
        isLoading = true
        errorMessage = nil

        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            // Convert PropertyCardModel to PropertyDetailsModel
            self.property = self.convertToDetailsModel(from: cardModel)
            self.isLoading = false
        }
    }

    func loadProperty(by propertyId: UUID) {
        isLoading = true
        errorMessage = nil
        self.propertyId = propertyId

        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // In real app, fetch from API
            // For now, find in mock data
            if let mockProperty = PropertyDetailsModel.mockProperties.first(where: {
                $0.id == propertyId
            }) {
                self.property = mockProperty
            } else {
                // If not found in detailed mock, use the default mock property
                self.property = PropertyDetailsModel.mockProperty
            }
            self.isLoading = false
        }
    }

    func toggleFavorite() {
        // Handle favorite action
        print("Toggled favorite for property: \(property?.id.uuidString ?? "unknown")")
        // In a real implementation, this would update the property's favorite status
    }

    func shareProperty() {
        showShareSheet = true
    }

    // MARK: - Private Methods
    private func convertToDetailsModel(from cardModel: PropertyCardModel) -> PropertyDetailsModel {
        // Extract numbers from strings
        let price = cardModel.price
        let size = extractSize(from: cardModel.specifications)
        let netRentalYield = extractPercentage(from: cardModel.netRentalYield)
        let capitalAppreciation = extractPercentage(from: cardModel.capitalAppreciation)
        let fiveYearReturn = extractPercentage(from: cardModel.fiveYearReturn)

        // Map investment strategy
        let investmentType: InvestmentType
        switch cardModel.investmentStrategy {
        case .capitalAppreciation:
            investmentType = .capitalAppreciation
        case .highYield:
            investmentType = .highYield
        case .balanced:
            investmentType = .balanced
        }

        // Calculate realistic investor numbers based on funding percentage and property price
        let estimatedInvestors = Int((cardModel.fundingPercentage / 100) * 420)
        let isFunded = cardModel.fundingPercentage >= 100

        // Calculate price per share based on minimum investment logic
        let minInvestment: Double = 5000
        let totalShares = Int(price / minInvestment)
        let pricePerShare = price / Double(totalShares)

        // Calculate expected return (yearly) from 5-year return
        let expectedYearlyReturn = fiveYearReturn / 5

        // Calculate net ROI based on rental yield minus expenses (realistic calculation)
        let netRoi = netRentalYield * 0.7  // Assuming 30% expenses

        // Create property details model with data from card model
        return PropertyDetailsModel(
            id: cardModel.id,
            name: cardModel.title,
            location: cardModel.location,
            images: cardModel.imageNames.isEmpty
                ? ["property_image_1", "property_image_2", "property_image_3"]
                : cardModel.imageNames,
            price: price,
            currency: "AED",
            investmentType: investmentType,
            fundingStatus: FundingStatus(
                currentInvestors: estimatedInvestors,
                targetInvestors: 420,
                percentageFunded: cardModel.fundingPercentage,
                daysLeft: isFunded ? 0 : Int.random(in: 5...30),
                totalInvestors: isFunded ? estimatedInvestors : nil
            ),
            keyMetrics: KeyMetrics(
                expectedReturn: expectedYearlyReturn,
                rentalYield: netRentalYield,
                netRoi: netRoi,
                growthRate: capitalAppreciation,
                pricePerShare: pricePerShare,
                totalShares: totalShares,
                minInvestment: minInvestment,
                currency: "AED"
            ),
            documents: mockDocuments,
            timeline: generateTimeline(isFunded: isFunded),
            exitStrategy: ExitStrategy(
                strategy: "5 Year Exit Strategy",
                years: 5,
                targetReturn: fiveYearReturn,
                description:
                    "Upon maturity after 5 years, the property will be sold at market value and proceeds distributed to investors"
            ),
            description:
                "Prime property in \(cardModel.location) offering excellent investment opportunities with strong rental yields and capital appreciation potential.",
            highlights: generateHighlights(for: cardModel),
            propertyType: extractPropertyType(from: cardModel.specifications),
            status: extractStatus(from: cardModel.specifications),
            size: size,
            distanceFromLandmark: cardModel.distanceFromBurjKhalifa,
            landmark: "Burj Khalifa",
            viewsCount: cardModel.likesCount,  // Use actual likes count
            fundedDate: isFunded
                ? Date().addingTimeInterval(-TimeInterval.random(in: 0...(30 * 24 * 3600))) : nil,
            currentValuation: price * (1 + capitalAppreciation / 100),  // Apply actual appreciation
            averageInvestment: estimatedInvestors > 0
                ? price / Double(estimatedInvestors) : minInvestment,
            annualGrossYield: netRentalYield,
            estimatedCapitalAppreciation: capitalAppreciation,
            investorPortfolio: isFunded
                ? generatePortfolio(
                    investmentAmount: minInvestment,
                    propertyPrice: price,
                    rentalYield: netRentalYield,
                    appreciation: capitalAppreciation
                ) : nil
        )
    }

    private func extractPrice(from priceString: String) -> Double {
        let cleanedString = priceString.replacingOccurrences(of: "AED", with: "")
            .replacingOccurrences(of: ",", with: "")
            .trimmingCharacters(in: .whitespaces)
        return Double(cleanedString) ?? 1_000_000
    }

    private func extractSize(from specifications: String) -> Double {
        // Extract size from specifications like "1 Bed | Rented | 1,001 Sq Ft."
        if let sizeRange = specifications.range(
            of: #"(\d+,?\d*)\s*Sq"#, options: .regularExpression)
        {
            let sizeString = String(specifications[sizeRange])
                .replacingOccurrences(of: ",", with: "")
                .replacingOccurrences(of: "Sq", with: "")
                .trimmingCharacters(in: .whitespaces)
            return Double(sizeString) ?? 1000
        }
        return 1000  // Default size
    }

    private func extractPropertyType(from specifications: String) -> String {
        let components = specifications.split(separator: "|").map {
            $0.trimmingCharacters(in: .whitespaces)
        }
        if let firstComponent = components.first {
            if firstComponent.contains("Studio") {
                return "Studio"
            } else if firstComponent.contains("1") || firstComponent.contains("One") {
                return "1BR"
            } else if firstComponent.contains("2") || firstComponent.contains("Two") {
                return "2BR"
            } else if firstComponent.contains("3") || firstComponent.contains("Three") {
                return "3BR"
            }
        }
        return "1BR"  // Default
    }

    private func extractStatus(from specifications: String) -> String {
        if specifications.contains("Rented") {
            return "Rented"
        } else if specifications.contains("Available") {
            return "Available"
        }
        return "Available"  // Default
    }

    private func extractPercentage(from percentageString: String) -> Double {
        let cleanedString = percentageString.replacingOccurrences(of: "%", with: "")
            .trimmingCharacters(in: .whitespaces)
        return Double(cleanedString) ?? 0
    }

    private func generateHighlights(for cardModel: PropertyCardModel) -> [String] {
        var highlights: [String] = []

        // Add location-based highlight
        if cardModel.location.contains("Marina") {
            highlights.append("Marina views")
        } else if cardModel.location.contains("Downtown") {
            highlights.append("City center location")
        }

        // Add yield-based highlight
        let yieldValue = extractPercentage(from: cardModel.netRentalYield)
        if yieldValue > 7 {
            highlights.append("High rental yield")
        }

        // Add strategy-based highlight
        switch cardModel.investmentStrategy {
        case .capitalAppreciation:
            highlights.append("High growth potential")
        case .highYield:
            highlights.append("Strong rental income")
        case .balanced:
            highlights.append("Balanced investment")
        }

        // Add generic highlights
        highlights.append("Professional property management")

        return highlights
    }

    // MARK: - Mock Data
    private var mockDocuments: [PropertyDocument] {
        [
            PropertyDocument(
                title: "Ownership documents",
                subtitle:
                    "The ownership documents of the property before it is sold and transferred to our SPV.",
                type: .ownership,
                url: nil
            ),
            PropertyDocument(
                title: "Valuation Report",
                subtitle: "Professional valuation report from certified valuators",
                type: .valuation,
                url: nil
            ),
            PropertyDocument(
                title: "Property Inspection",
                subtitle: "Detailed inspection report including structural analysis",
                type: .inspection,
                url: nil
            ),
        ]
    }

    private func generateTimeline(isFunded: Bool) -> [PropertyTimeline] {
        if isFunded {
            // Funded property timeline
            return [
                PropertyTimeline(
                    title: "Establishing an SPV",
                    date: Date().addingTimeInterval(-120 * 24 * 3600),  // 120 days ago
                    status: .completed
                ),
                PropertyTimeline(
                    title: "Fund Transfer",
                    date: Date().addingTimeInterval(-90 * 24 * 3600),  // 90 days ago
                    status: .completed
                ),
                PropertyTimeline(
                    title: "Title Deed Transfer and Share Issuance",
                    date: Date().addingTimeInterval(-60 * 24 * 3600),  // 60 days ago
                    status: .completed
                ),
                PropertyTimeline(
                    title: "First Rental Payment",
                    date: Date().addingTimeInterval(-30 * 24 * 3600),  // 30 days ago
                    status: .completed
                ),
                PropertyTimeline(
                    title: "Second Rental Payment",
                    date: Date().addingTimeInterval(60 * 24 * 3600),  // 60 days from now
                    status: .upcoming
                ),
            ]
        } else {
            // Not yet funded property timeline
            return [
                PropertyTimeline(
                    title: "Establishing an SPV",
                    date: Date().addingTimeInterval(-30 * 24 * 3600),  // 30 days ago
                    status: .completed
                ),
                PropertyTimeline(
                    title: "Fund Transfer",
                    date: Date().addingTimeInterval(7 * 24 * 3600),  // 7 days from now
                    status: .upcoming
                ),
                PropertyTimeline(
                    title: "Title Deed Transfer and Share Issuance",
                    date: Date().addingTimeInterval(30 * 24 * 3600),  // 30 days from now
                    status: .upcoming
                ),
                PropertyTimeline(
                    title: "First Rental Payment",
                    date: Date().addingTimeInterval(90 * 24 * 3600),  // 90 days from now
                    status: .upcoming
                ),
                PropertyTimeline(
                    title: "Second Rental Payment",
                    date: Date().addingTimeInterval(180 * 24 * 3600),  // 180 days from now
                    status: .upcoming
                ),
            ]
        }
    }

    private func generatePortfolio(
        investmentAmount: Double,
        propertyPrice: Double,
        rentalYield: Double,
        appreciation: Double
    ) -> InvestorPortfolio {
        // Calculate ownership percentage
        let ownershipPercentage = investmentAmount / propertyPrice

        // Calculate rental income (assuming property has been rented for 1 year)
        let annualRentalIncome = propertyPrice * (rentalYield / 100)
        let totalRentEarned = annualRentalIncome  // 1 year of rent
        let rentShare = totalRentEarned * ownershipPercentage

        // Calculate appreciation
        let totalAppreciation = propertyPrice * (appreciation / 100)
        let appreciationShare = totalAppreciation * ownershipPercentage

        return InvestorPortfolio(
            investmentValue: investmentAmount,
            rentEarnedTotal: totalRentEarned,
            rentEarnedShare: rentShare,
            totalPropertyAppreciation: totalAppreciation,
            appreciationShare: appreciationShare,
            currency: "AED"
        )
    }

    private var mockPortfolio: InvestorPortfolio {
        // This is used as a fallback when not using generatePortfolio
        InvestorPortfolio(
            investmentValue: 5_000,
            rentEarnedTotal: 55_000,
            rentEarnedShare: 5_000,
            totalPropertyAppreciation: 100_000,
            appreciationShare: 15_123,
            currency: "AED"
        )
    }
}

// MARK: - Helper Extension
extension Int {
    fileprivate func clamped(to range: ClosedRange<Int>) -> Int {
        return Swift.min(Swift.max(self, range.lowerBound), range.upperBound)
    }
}
