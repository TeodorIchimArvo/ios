//
//  PropertyDetailsAPIResponse.swift
//  Networking
//
//  Created by Farid Shabonov on 15.01.2025.
//

import Foundation

// MARK: - Property Details API Model
public struct PropertyDetailsAPI: Codable {
    public let id: String
    public let title: String
    public let status: String
    public let classification: String?
    public let bedrooms: Int?
    public let ownershipStatus: OwnershipStatus?
    public let bathrooms: Int?
    public let sizeSqm: Double?
    public let sizeSqFt: Double?
    public let rented: Bool?
    public let descriptions: PropertyDescriptions
    public let badges: PropertyBadgesDetails
    public let media: PropertyMediaDetails
    public let location: PropertyLocationDetails
    public let funding: PropertyFundingDetails
    public let popularity: PropertyPopularity?
    public let yield: PropertyYield?
    public let financials: PropertyFinancials
    public let leasing: PropertyLeasing?
    public let investmentStrategyMain: [PropertyInvestmentStrategyMain]?
    public let investmentStrategySections: [PropertyInvestmentStrategySection]?
    public let nextSteps: PropertyNextSteps?
    public let investorCommunication: PropertyInvestorCommunication?
    public let documentsGrouped: [PropertyDocumentGroup]
    public let propertyComparison: PropertyComparison?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case status
        case classification
        case bedrooms
        case ownershipStatus
        case bathrooms
        case sizeSqm
        case sizeSqFt
        case rented
        case descriptions
        case badges
        case media
        case location
        case funding
        case popularity
        case yield
        case financials
        case leasing
        case investmentStrategyMain
        case investmentStrategySections
        case nextSteps
        case investorCommunication
        case documentsGrouped
        case propertyComparison
    }

    public enum OwnershipStatus: String, Codable {
        case rented = "rented"
        case sold = "sold"
    }
}

// MARK: - Property Descriptions
public struct PropertyDescriptions: Codable {
    public let short: String?
    public let long: String?
    public let amenities: [String]?
    public let building: [String]?
}

// MARK: - Property Media Details
public struct PropertyMediaDetails: Codable {
    public let images: [String]
    public let virtualTourUrl: String?

    enum CodingKeys: String, CodingKey {
        case images
        case virtualTourUrl
    }
}

// MARK: - Property Location Details
public struct PropertyLocationDetails: Codable {
    public let city: String?
    public let mapLat: Double?
    public let mapLng: Double?
    public let distanceToLandmarkKm: Double?
    public let landmark: String?
    public let extent: [PropertyLocationExtentPoint]?

    enum CodingKeys: String, CodingKey {
        case city
        case mapLat
        case mapLng
        case distanceToLandmarkKm
        case landmark
        case extent
    }
}

// MARK: - Property Location Extent Point
public struct PropertyLocationExtentPoint: Codable {
    public let lat: Double
    public let lng: Double
}

// MARK: - Property Funding Details
public struct PropertyFundingDetails: Codable {
    public let fundedAmount: Double
    public let totalAmount: Double?
    public let investors: Int
    public let averageInvestment: Double?
    public let netRentalReturn: Double?
    public let valueGrowth: Double?
    public let fiveYearReturn: Double?
    public let lastUpdated: String?
    public let timeline: PropertyTimeline

    enum CodingKeys: String, CodingKey {
        case fundedAmount
        case totalAmount
        case investors
        case averageInvestment
        case netRentalReturn
        case valueGrowth
        case fiveYearReturn
        case lastUpdated
        case timeline
    }
}

// MARK: - Property Timeline
public struct PropertyTimeline: Codable {
    public let status: TimelineStatus
    public let events: [PropertyTimelineEvent]

    public enum TimelineStatus: String, Codable {
        case fundingTimeline = "funding-timeline"
        case fundedProcessing = "funded-processing"
        case fundedClosed = "funded-closed"
        case none = "none"
    }
}

// MARK: - Property Timeline Event
public struct PropertyTimelineEvent: Codable {
    public let label: String
    public let date: String  // YYYY-MM-DD
    public let description: String?
    public let status: TimelineEventStatus?
    public let isSecure: Bool?
    public let documents: [PropertyTimelineDocument]?

    public enum TimelineEventStatus: String, Codable {
        case pending = "pending"
        case completed = "completed"
        case inProgress = "in_progress"
    }
}

// MARK: - Property Timeline Document
public struct PropertyTimelineDocument: Codable {
    public let title: String
    public let url: String
    public let language: String?
}

// MARK: - Property Document Group
public struct PropertyDocumentGroup: Codable {
    public let title: String
    public let previewUrl: String?
    public let files: [PropertyDocumentFile]

    enum CodingKeys: String, CodingKey {
        case title
        case previewUrl
        case files
    }
}

// MARK: - Property Document File
public struct PropertyDocumentFile: Codable {
    public let fileName: String?
    public let language: DocumentLanguage
    public let signedUrl: String?
    public let suffix: String?

    enum CodingKeys: String, CodingKey {
        case fileName
        case language
        case signedUrl
        case suffix
    }

    public enum DocumentLanguage: String, Codable {
        case en = "en"
        case ar = "ar"
    }
}

// MARK: - Property Badges Details
public struct PropertyBadgesDetails: Codable {
    public let custom: [PropertyCustomBadge]?

    enum CodingKeys: String, CodingKey {
        case custom
    }
}

// MARK: - Property Custom Badge
public struct PropertyCustomBadge: Codable {
    public let title: String
    public let description: String?
    public let iconSvg: String?
    public let data: PropertyBadgeData?

    enum CodingKeys: String, CodingKey {
        case title
        case description
        case iconSvg
        case data
    }
}

// MARK: - Property Badge Data
public struct PropertyBadgeData: Codable {
    public let price: Double?

    enum CodingKeys: String, CodingKey {
        case price
    }
}

// MARK: - Property Popularity
public struct PropertyPopularity: Codable {
    public let peopleViewed7d: Int?
    public let peopleViewedLifetime: Int?

    enum CodingKeys: String, CodingKey {
        case peopleViewed7d
        case peopleViewedLifetime
    }
}

// MARK: - Property Yield
public struct PropertyYield: Codable {
    public let currentValuation: Double?
    public let latestValuationDate: String?

    enum CodingKeys: String, CodingKey {
        case currentValuation
        case latestValuationDate
    }
}

// MARK: - Property Financials
public struct PropertyFinancials: Codable {
    public let est5YearReturn: Double?
    public let investmentCost: Double?
    public let annualGrossRent: Double?
    public let serviceCharges: Double?
    public let rentalReturn: Double?
    public let annualRent: Double?
    public let annualCosts: Double?
    public let annualNetYield: Double?
    public let annualRentalReturn: Double?
    public let annualValueGrowth: Double?
    public let documents: [PropertyFinancialDocument]?
    public let annualNetRentalReturn: Double?
    public let annualTotalReturn: Double?
    public let annualNetRentalReturnAmount: Double?

    enum CodingKeys: String, CodingKey {
        case est5YearReturn
        case investmentCost
        case annualGrossRent
        case serviceCharges
        case rentalReturn
        case annualRent
        case annualCosts
        case annualNetYield
        case annualRentalReturn
        case annualValueGrowth
        case documents
        case annualNetRentalReturn
        case annualTotalReturn
        case annualNetRentalReturnAmount
    }
}

// MARK: - Property Financial Document
public struct PropertyFinancialDocument: Codable {
    public let title: String
    public let subtitle: String?
    public let languages: [PropertyFinancialDocumentLanguage]?

    enum CodingKeys: String, CodingKey {
        case title
        case subtitle
        case languages
    }
}

// MARK: - Property Financial Document Language
public struct PropertyFinancialDocumentLanguage: Codable {
    public let language: String
    public let url: String
    public let suffix: String?

    enum CodingKeys: String, CodingKey {
        case language
        case url
        case suffix
    }
}

// MARK: - Property Leasing
public struct PropertyLeasing: Codable {
    public let strategy: String?
    public let title: String?
    public let description: String?
    public let icon: String?

    enum CodingKeys: String, CodingKey {
        case strategy
        case title
        case description
        case icon
    }
}

// MARK: - Property Investment Strategy Main
public struct PropertyInvestmentStrategyMain: Codable {
    public let title: String
    public let description: String?
    public let svg: String?

    enum CodingKeys: String, CodingKey {
        case title
        case description
        case svg
    }
}

// MARK: - Property Investment Strategy Section
public struct PropertyInvestmentStrategySection: Codable {
    public let title: String
    public let description: String?
    public let highlights: [String]?

    enum CodingKeys: String, CodingKey {
        case title
        case description
        case highlights
    }
}

// MARK: - Property Next Steps
public struct PropertyNextSteps: Codable {
    public let firstRentalPayment: PropertyFirstRentalPayment?
    public let documents: [PropertyNextStepsDocument]?

    enum CodingKeys: String, CodingKey {
        case firstRentalPayment
        case documents
    }
}

// MARK: - Property First Rental Payment
public struct PropertyFirstRentalPayment: Codable {
    public let guaranteed: Bool?
    public let daysAfterClosing: Int?

    enum CodingKeys: String, CodingKey {
        case guaranteed
        case daysAfterClosing
    }
}

// MARK: - Property Next Steps Document
public struct PropertyNextStepsDocument: Codable {
    public let title: String
    public let subtitle: String?
    public let languages: [PropertyFinancialDocumentLanguage]?

    enum CodingKeys: String, CodingKey {
        case title
        case subtitle
        case languages
    }
}

// MARK: - Property Investor Communication
public struct PropertyInvestorCommunication: Codable {
    public let whatsapp: PropertyWhatsApp?
    public let forum: PropertyForum?

    enum CodingKeys: String, CodingKey {
        case whatsapp
        case forum
    }
}

// MARK: - Property WhatsApp
public struct PropertyWhatsApp: Codable {
    public let link: String?

    enum CodingKeys: String, CodingKey {
        case link
    }
}

// MARK: - Property Forum
public struct PropertyForum: Codable {
    public let enabled: Bool?
    public let link: String?

    enum CodingKeys: String, CodingKey {
        case enabled
        case link
    }
}

// MARK: - Property Comparison
public struct PropertyComparison: Codable {
    public let pricePerSqFt: PropertyPricePerSqFt?
    public let occupancy: PropertyOccupancy?
    public let maintenance: PropertyMaintenance?

    enum CodingKeys: String, CodingKey {
        case pricePerSqFt
        case occupancy
        case maintenance
    }
}

// MARK: - Property Price Per Sq Ft
public struct PropertyPricePerSqFt: Codable {
    public let avgInArea: Double?
    public let thisProperty: Double?

    enum CodingKeys: String, CodingKey {
        case avgInArea
        case thisProperty
    }
}

// MARK: - Property Occupancy
public struct PropertyOccupancy: Codable {
    public let avgInArea: Double?
    public let thisProperty: Double?

    enum CodingKeys: String, CodingKey {
        case avgInArea
        case thisProperty
    }
}

// MARK: - Property Maintenance
public struct PropertyMaintenance: Codable {
    public let title: String?
    public let description: String?

    enum CodingKeys: String, CodingKey {
        case title
        case description
    }
}
