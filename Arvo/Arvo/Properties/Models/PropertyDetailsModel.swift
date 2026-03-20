//
//  PropertyDetailsModel.swift
//  Arvo
//
//  Created by Farid Shabonov on 14.09.2025.
//

import DesignSystem
import Foundation
import SwiftUI

// MARK: - PropertyDetailsModel Model
struct PropertyDetailsModel: Identifiable {
    let id: UUID
    let name: String
    let location: String
    let images: [String]  // URL strings or asset names
    let price: Double
    let currency: String
    let investmentType: InvestmentType
    let fundingStatus: FundingStatus
    let keyMetrics: KeyMetrics
    let documents: [PropertyDocument]
    let timeline: [PropertyTimeline]
    let exitStrategy: ExitStrategy
    let description: String
    let highlights: [String]

    // Additional property details
    let propertyType: String  // e.g., "Studio", "1BR", etc.
    let status: String  // e.g., "Rented"
    let size: Double  // in sq. ft.
    let distanceFromLandmark: String  // e.g., "1.45 km"
    let landmark: String  // e.g., "Burj Khalifa"
    let viewsCount: Int
    let fundedDate: Date?
    let currentValuation: Double
    let averageInvestment: Double
    let annualGrossYield: Double
    let estimatedCapitalAppreciation: Double
    var discountToValuation: Double?
    let investorPortfolio: InvestorPortfolio?

    var formattedPrice: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: price)) ?? "\(currency) \(price)"
    }
}

// MARK: - Funding Status
struct FundingStatus {
    let currentInvestors: Int
    let targetInvestors: Int
    let percentageFunded: Double
    let daysLeft: Int
    let totalInvestors: Int?

    var formattedPercentage: String {
        return "\(Int(percentageFunded))%"
    }

    var isFunded: Bool {
        return percentageFunded >= 100
    }
}

// MARK: - Key Metrics
struct KeyMetrics {
    let expectedReturn: Double
    let rentalYield: Double
    let netRoi: Double
    let growthRate: Double
    let pricePerShare: Double
    let totalShares: Int
    let minInvestment: Double
    let currency: String

    var formattedExpectedReturn: String {
        return "\(expectedReturn)%"
    }

    var formattedRentalYield: String {
        return "\(rentalYield)% p.a."
    }

    var formattedNetRoi: String {
        return "\(netRoi)%"
    }

    var formattedGrowthRate: String {
        return "\(growthRate > 0 ? "+" : "")\(growthRate)%"
    }

    var formattedPricePerShare: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: pricePerShare))
            ?? "\(currency) \(pricePerShare)"
    }

    var formattedMinInvestment: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: minInvestment))
            ?? "\(currency) \(minInvestment)"
    }
}

// MARK: - Investment Type
enum InvestmentType {
    case capitalAppreciation
    case highYield
    case balanced
    case newListing
}

// MARK: - Property Document
struct PropertyDocument: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String?
    let type: DocumentType
    let url: String?

    enum DocumentType {
        case ownership
        case valuation
        case inspection
        case legal
        case financial
    }
}

// MARK: - Timeline Item
struct PropertyTimeline {
    let title: String
    let date: Date
    let status: TimelineItemStatus

    enum TimelineItemStatus {
        case completed
        case inProgress
        case upcoming
    }
}

// MARK: - Exit Strategy
struct ExitStrategy {
    let strategy: String
    let years: Int
    let targetReturn: Double
    let description: String

    var formattedTargetReturn: String {
        return "\(targetReturn)%"
    }
}

// MARK: - Investor Portfolio
struct InvestorPortfolio {
    let investmentValue: Double
    let rentEarnedTotal: Double
    let rentEarnedShare: Double
    let totalPropertyAppreciation: Double
    let appreciationShare: Double
    let currency: String

    var formattedInvestmentValue: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: investmentValue))
            ?? "\(currency) \(investmentValue)"
    }

    var formattedRentEarnedTotal: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: rentEarnedTotal))
            ?? "\(currency) \(rentEarnedTotal)"
    }

    var formattedRentEarnedShare: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: rentEarnedShare))
            ?? "\(currency) \(rentEarnedShare)"
    }

    var formattedTotalPropertyAppreciation: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: totalPropertyAppreciation))
            ?? "\(currency) \(totalPropertyAppreciation)"
    }

    var formattedAppreciationShare: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: appreciationShare))
            ?? "\(currency) \(appreciationShare)"
    }
}

// MARK: - Mock Data (Preview and Test Only)
#if DEBUG
    extension PropertyDetailsModel {
        static let mockProperty = PropertyDetailsModel(
            id: PropertyCardModel.mockedFirstProperty.id,
            name: PropertyCardModel.mockedFirstProperty.title,
            location: PropertyCardModel.mockedFirstProperty.location,
            images: PropertyCardModel.mockedFirstProperty.imageNames,
            price: PropertyCardModel.mockedFirstProperty.price,
            currency: "AED",
            investmentType: .capitalAppreciation,
            fundingStatus: FundingStatus(
                currentInvestors: 246,
                targetInvestors: 500,
                percentageFunded: 69,
                daysLeft: 14,
                totalInvestors: 246
            ),
            keyMetrics: KeyMetrics(
                expectedReturn: 10,
                rentalYield: 7.2,
                netRoi: 3.6,
                growthRate: 5.6,
                pricePerShare: 500,
                totalShares: 2290,
                minInvestment: 5000,
                currency: "AED"
            ),
            documents: [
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
            ],
            timeline: [
                PropertyTimeline(
                    title: "Establishing an SPV",
                    date: Calendar.current.date(
                        from: DateComponents(year: 2025, month: 4, day: 15))!,
                    status: .completed
                ),
                PropertyTimeline(
                    title: "Fund Transfer",
                    date: Calendar.current.date(
                        from: DateComponents(year: 2025, month: 4, day: 15))!,
                    status: .completed
                ),
                PropertyTimeline(
                    title: "Title Deed Transfer and Share Issuance",
                    date: Calendar.current.date(
                        from: DateComponents(year: 2025, month: 4, day: 15))!,
                    status: .inProgress
                ),
                PropertyTimeline(
                    title: "First Rental Payment",
                    date: Calendar.current.date(
                        from: DateComponents(year: 2025, month: 6, day: 30))!,
                    status: .upcoming
                ),
                PropertyTimeline(
                    title: "Second Rental Payment",
                    date: Calendar.current.date(
                        from: DateComponents(year: 2025, month: 9, day: 30))!,
                    status: .upcoming
                ),
            ],
            exitStrategy: ExitStrategy(
                strategy: "5 Year Exit Strategy",
                years: 5,
                targetReturn: 42.6,
                description:
                    "Upon maturity after 5 years, the property will be sold at market value and proceeds distributed to investors"
            ),
            description:
                "Prime studio apartment in the heart of Dubai's prestigious Hartland Greens community. This modern property offers excellent rental yields and strong capital appreciation potential.",
            highlights: [
                "Prime location in Hartland Greens",
                "High rental demand area",
                "Modern amenities and finishes",
                "Professional property management",
            ],
            propertyType: "Studio",
            status: "Rented",
            size: 1002,
            distanceFromLandmark: "1.45 km",
            landmark: "Burj Khalifa",
            viewsCount: 69420,
            fundedDate: Calendar.current.date(from: DateComponents(year: 2025, month: 4, day: 20)),
            currentValuation: 1_298_000,
            averageInvestment: 14_900,
            annualGrossYield: 7.32,
            estimatedCapitalAppreciation: 9.86,
            discountToValuation: 10.0,
            investorPortfolio: InvestorPortfolio(
                investmentValue: 5_000,
                rentEarnedTotal: 55_000,
                rentEarnedShare: 5_000,
                totalPropertyAppreciation: 100_000,
                appreciationShare: 15_123,
                currency: "AED"
            )
        )

        static let mockProperties: [PropertyDetailsModel] = [
            mockProperty,
            PropertyDetailsModel(
                id: PropertyCardModel.mockedSecondProperty.id,
                name: PropertyCardModel.mockedSecondProperty.title,
                location: PropertyCardModel.mockedSecondProperty.location,
                images: PropertyCardModel.mockedSecondProperty.imageNames,
                price: PropertyCardModel.mockedSecondProperty.price,
                currency: "AED",
                investmentType: .highYield,
                fundingStatus: FundingStatus(
                    currentInvestors: 25,
                    targetInvestors: 40,
                    percentageFunded: 62.5,
                    daysLeft: 15,
                    totalInvestors: nil
                ),
                keyMetrics: KeyMetrics(
                    expectedReturn: 12,
                    rentalYield: 8.5,
                    netRoi: 4.2,
                    growthRate: 4.8,
                    pricePerShare: 750,
                    totalShares: 2467,
                    minInvestment: 7500,
                    currency: "AED"
                ),
                documents: mockProperty.documents,
                timeline: mockProperty.timeline,
                exitStrategy: ExitStrategy(
                    strategy: "7 Year Exit Strategy",
                    years: 7,
                    targetReturn: 58.2,
                    description:
                        "Long-term hold strategy focusing on rental income accumulation with strategic exit timing"
                ),
                description: "Luxury 1-bedroom apartment with stunning marina views",
                highlights: ["Marina views", "High rental yield", "Premium location"],
                propertyType: "1BR",
                status: "Rented",
                size: 1500,
                distanceFromLandmark: "2.3 km",
                landmark: "Burj Al Arab",
                viewsCount: 45230,
                fundedDate: nil,
                currentValuation: 2_100_000,
                averageInvestment: 46_250,
                annualGrossYield: 8.5,
                estimatedCapitalAppreciation: 12.3,
                discountToValuation: 10.0,
                investorPortfolio: nil
            ),
            PropertyDetailsModel(
                id: PropertyCardModel.mockedThirdProperty.id,
                name: PropertyCardModel.mockedThirdProperty.title,
                location: PropertyCardModel.mockedThirdProperty.location,
                images: PropertyCardModel.mockedThirdProperty.imageNames,
                price: PropertyCardModel.mockedThirdProperty.price,
                currency: "AED",
                investmentType: .balanced,
                fundingStatus: FundingStatus(
                    currentInvestors: 8,
                    targetInvestors: 30,
                    percentageFunded: 26.7,
                    daysLeft: 25,
                    totalInvestors: nil
                ),
                keyMetrics: KeyMetrics(
                    expectedReturn: 9,
                    rentalYield: 6.5,
                    netRoi: 3.2,
                    growthRate: 6.2,
                    pricePerShare: 1000,
                    totalShares: 3500,
                    minInvestment: 10000,
                    currency: "AED"
                ),
                documents: mockProperty.documents,
                timeline: mockProperty.timeline,
                exitStrategy: ExitStrategy(
                    strategy: "5 Year Exit Strategy",
                    years: 5,
                    targetReturn: 45.0,
                    description:
                        "Balanced approach combining rental income and capital appreciation"
                ),
                description: "Spacious family villa in gated community",
                highlights: ["Family-friendly", "Gated community", "Garden space"],
                propertyType: "Villa",
                status: "Available",
                size: 3500,
                distanceFromLandmark: "5.2 km",
                landmark: "Dubai Mall",
                viewsCount: 12340,
                fundedDate: nil,
                currentValuation: 3_800_000,
                averageInvestment: 116_667,
                annualGrossYield: 6.5,
                estimatedCapitalAppreciation: 8.2,
                discountToValuation: 10.0,
                investorPortfolio: nil
            ),
            PropertyDetailsModel(
                id: PropertyCardModel.mockedForthProperty.id,
                name: PropertyCardModel.mockedForthProperty.title,
                location: PropertyCardModel.mockedForthProperty.location,
                images: PropertyCardModel.mockedForthProperty.imageNames,
                price: PropertyCardModel.mockedForthProperty.price,
                currency: "AED",
                investmentType: .newListing,
                fundingStatus: FundingStatus(
                    currentInvestors: 0,
                    targetInvestors: 60,
                    percentageFunded: 0,
                    daysLeft: 30,
                    totalInvestors: nil
                ),
                keyMetrics: KeyMetrics(
                    expectedReturn: 11,
                    rentalYield: 7.8,
                    netRoi: 4.0,
                    growthRate: 5.2,
                    pricePerShare: 600,
                    totalShares: 3750,
                    minInvestment: 6000,
                    currency: "AED"
                ),
                documents: mockProperty.documents,
                timeline: mockProperty.timeline,
                exitStrategy: ExitStrategy(
                    strategy: "10 Year Exit Strategy",
                    years: 10,
                    targetReturn: 85.0,
                    description: "Commercial property with long-term lease potential"
                ),
                description: "Modern office space in Dubai's business district",
                highlights: ["Commercial property", "Business district", "New listing"],
                propertyType: "Office",
                status: "Available",
                size: 2200,
                distanceFromLandmark: "0.8 km",
                landmark: "DIFC",
                viewsCount: 8765,
                fundedDate: nil,
                currentValuation: 2_250_000,
                averageInvestment: 37_500,
                annualGrossYield: 7.8,
                estimatedCapitalAppreciation: 11.0,
                discountToValuation: 10.0,
                investorPortfolio: nil
            ),
            PropertyDetailsModel(
                id: PropertyCardModel.mockedFifthProperty.id,
                name: PropertyCardModel.mockedFifthProperty.title,
                location: PropertyCardModel.mockedFifthProperty.location,
                images: PropertyCardModel.mockedFifthProperty.imageNames,
                price: PropertyCardModel.mockedFifthProperty.price,
                currency: "AED",
                investmentType: .newListing,
                fundingStatus: FundingStatus(
                    currentInvestors: 0,
                    targetInvestors: 60,
                    percentageFunded: 0,
                    daysLeft: 30,
                    totalInvestors: nil
                ),
                keyMetrics: KeyMetrics(
                    expectedReturn: 11,
                    rentalYield: 7.8,
                    netRoi: 4.0,
                    growthRate: 5.2,
                    pricePerShare: 600,
                    totalShares: 3750,
                    minInvestment: 6000,
                    currency: "AED"
                ),
                documents: mockProperty.documents,
                timeline: mockProperty.timeline,
                exitStrategy: ExitStrategy(
                    strategy: "10 Year Exit Strategy",
                    years: 10,
                    targetReturn: 85.0,
                    description: "Commercial property with long-term lease potential"
                ),
                description: "Modern office space in Dubai's business district",
                highlights: ["Commercial property", "Business district", "New listing"],
                propertyType: "Office",
                status: "Available",
                size: 2200,
                distanceFromLandmark: "0.8 km",
                landmark: "DIFC",
                viewsCount: 8765,
                fundedDate: nil,
                currentValuation: 2_250_000,
                averageInvestment: 37_500,
                annualGrossYield: 7.8,
                estimatedCapitalAppreciation: 11.0,
                discountToValuation: 10.0,
                investorPortfolio: nil
            ),
        ]
    }
#endif
