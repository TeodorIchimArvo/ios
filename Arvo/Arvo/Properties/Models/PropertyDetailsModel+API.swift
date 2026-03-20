//
//  PropertyDetailsModel+API.swift
//  Arvo
//
//  Created by Farid Shabonov on 15.01.2025.
//

import CoreLocation
import Foundation
import Networking

extension PropertyDetailsModel {
    /// Creates PropertyDetailsModel from PropertyDetailsAPI
    /// Maps API response structure to existing PropertyDetailsModel format
    init(from apiModel: PropertyDetailsAPI) {
        // Convert string ID to UUID - fail if conversion fails to prevent "property not found" errors
        guard let id = UUID(uuidString: apiModel.id) else {
            print(
                "❌ PropertyDetailsModel+API: Failed to convert property ID '\(apiModel.id)' to UUID"
            )
            fatalError(
                "Invalid property ID format: \(apiModel.id). Property ID must be a valid UUID string."
            )
        }

        // Map name from title
        let name = apiModel.title

        // Map location (city only, area removed from API)
        let location = apiModel.location.city ?? "Dubai"

        // Map images
        let images = apiModel.media.images

        // Map price (need to calculate from funding or use a default)
        // API doesn't have direct price in details, use totalAmount from funding
        let price = apiModel.funding.totalAmount ?? 0.0

        // Currency is always AED for UAE properties
        let currency = "AED"

        // Map investment type from investmentStrategy (not in details API, default to balanced)
        // This would need to come from the list API or be passed separately
        let investmentType: InvestmentType = .balanced

        // Map funding status
        let percentageFunded =
            apiModel.funding.totalAmount.map { totalAmount in
                totalAmount > 0 ? (apiModel.funding.fundedAmount / totalAmount) * 100.0 : 0.0
            } ?? 0.0

        // Calculate days left from timeline events
        var daysLeft = 0
        if let firstUpcomingEvent = apiModel.funding.timeline.events.first(where: { event in
            // Find first event with date in the future
            if let eventDate = Self.parseDate(event.date) {
                return eventDate > Date()
            }
            return false
        }) {
            if let eventDate = Self.parseDate(firstUpcomingEvent.date) {
                let calendar = Calendar.current
                let components = calendar.dateComponents([.day], from: Date(), to: eventDate)
                daysLeft = max(0, components.day ?? 0)
            }
        }

        let fundingStatus = FundingStatus(
            currentInvestors: apiModel.funding.investors,
            targetInvestors: apiModel.funding.investors,  // API doesn't have target, use current
            percentageFunded: percentageFunded,
            daysLeft: daysLeft,
            totalInvestors: apiModel.funding.investors
        )

        // Map key metrics from financials and funding sections
        // Calculate expected return from fiveYearReturn in funding or financials
        let expectedReturn =
            apiModel.funding.fiveYearReturn ?? apiModel.financials.est5YearReturn ?? 0.0

        // Calculate price per share (totalAmount / investors, or default)
        let pricePerShare =
            apiModel.funding.totalAmount.map { totalAmount in
                apiModel.funding.investors > 0
                    ? totalAmount / Double(apiModel.funding.investors) : 0.0
            } ?? 0.0

        // Calculate total shares (simplified - would need actual share calculation)
        let totalShares = Int((apiModel.funding.totalAmount ?? 0.0) / max(pricePerShare, 1.0))

        // Min investment (use averageInvestment from funding or default)
        let minInvestment = apiModel.funding.averageInvestment ?? 5000.0

        let keyMetrics = KeyMetrics(
            expectedReturn: expectedReturn,
            rentalYield: apiModel.financials.annualRentalReturn ?? apiModel.financials.rentalReturn
                ?? 0.0,
            netRoi: apiModel.financials.annualNetRentalReturn ?? apiModel.financials.annualNetYield
                ?? 0.0,
            growthRate: apiModel.financials.annualValueGrowth ?? apiModel.funding.valueGrowth
                ?? 0.0,
            pricePerShare: pricePerShare,
            totalShares: totalShares,
            minInvestment: minInvestment,
            currency: "AED"
        )

        // Map documents from documentsGrouped
        var documents: [PropertyDocument] = []
        for group in apiModel.documentsGrouped {
            for file in group.files {
                if let signedUrl = file.signedUrl {
                    let documentType: PropertyDocument.DocumentType = {
                        let titleLower = group.title.lowercased()
                        if titleLower.contains("ownership") || titleLower.contains("title") {
                            return .ownership
                        } else if titleLower.contains("valuation")
                            || titleLower.contains("appraisal")
                        {
                            return .valuation
                        } else if titleLower.contains("inspection") {
                            return .inspection
                        } else if titleLower.contains("legal") {
                            return .legal
                        } else if titleLower.contains("financial") {
                            return .financial
                        } else {
                            return .legal
                        }
                    }()

                    documents.append(
                        PropertyDocument(
                            title: file.fileName ?? group.title,
                            subtitle: group.title,
                            type: documentType,
                            url: signedUrl
                        ))
                }
            }
        }

        // Map timeline from funding.timeline.events
        var timelineItems: [PropertyTimeline] = []
        for event in apiModel.funding.timeline.events {
            if let eventDate = Self.parseDate(event.date) {
                let status: PropertyTimeline.TimelineItemStatus = {
                    // Use status from API if available
                    if let eventStatus = event.status {
                        switch eventStatus {
                        case .completed:
                            return .completed
                        case .inProgress:
                            return .inProgress
                        case .pending:
                            return .upcoming
                        }
                    }
                    // Fallback: no status from API — infer from date
                    // but only mark as completed if there's a later event
                    // that is explicitly in-progress or completed
                    let sortedEvents = apiModel.funding.timeline.events.compactMap {
                        e -> (date: Date, event: PropertyTimelineEvent)? in
                        guard let d = Self.parseDate(e.date) else { return nil }
                        return (date: d, event: e)
                    }.sorted { $0.date < $1.date }

                    let currentIndex = sortedEvents.firstIndex(where: { $0.event.date == event.date })

                    // Find the first event that is explicitly in-progress
                    let firstInProgressIndex = sortedEvents.firstIndex(where: {
                        $0.event.status == .inProgress
                    })

                    if let inProgressIdx = firstInProgressIndex,
                       let currentIdx = currentIndex {
                        if currentIdx < inProgressIdx {
                            return .completed
                        }
                        if currentIdx == inProgressIdx {
                            return .inProgress
                        }
                        return .upcoming
                    }

                    // No in-progress marker: use date-based inference
                    // but mark the first future event as in-progress
                    if eventDate < Date() {
                        return .completed
                    }
                    if let firstFuture = sortedEvents.first(where: { $0.date > Date() }),
                       firstFuture.event.date == event.date {
                        return .inProgress
                    }
                    return .upcoming
                }()

                timelineItems.append(
                    PropertyTimeline(
                        title: event.label,
                        date: eventDate,
                        status: status
                    ))
            }
        }
        let timeline = timelineItems.sorted { $0.date < $1.date }

        // Map exit strategy (not in API, create default)
        let exitStrategy = ExitStrategy(
            strategy: "7 Year Exit Strategy",
            years: 7,
            targetReturn: apiModel.funding.fiveYearReturn ?? apiModel.financials.est5YearReturn
                ?? 50.0,
            description:
                "Long-term hold strategy focusing on rental income accumulation with strategic exit timing"
        )

        // Map description
        let description = apiModel.descriptions.long ?? apiModel.descriptions.short ?? ""

        // Map highlights from descriptions.amenities and descriptions.building
        var highlights: [String] = []
        if let amenities = apiModel.descriptions.amenities {
            highlights.append(contentsOf: amenities)
        }
        if let building = apiModel.descriptions.building {
            highlights.append(contentsOf: building)
        }
        let finalHighlights =
            highlights.isEmpty ? ["Premium location", "Modern amenities"] : highlights

        // Map property type
        let propertyType: String
        if let bedrooms = apiModel.bedrooms {
            if bedrooms == 0 {
                propertyType = "Studio"
            } else {
                propertyType = "\(bedrooms)BR"
            }
        } else {
            propertyType = "Property"
        }

        // Map status
        let status: String
        if let rented = apiModel.rented {
            status = rented ? "Rented" : "Available"
        } else {
            status = apiModel.status.replacingOccurrences(of: "_", with: " ").capitalized
        }

        // Map size (in sq. ft.)
        let size = apiModel.sizeSqFt ?? (apiModel.sizeSqm.map { $0 * 10.764 }) ?? 0.0

        // Map distance from landmark (use API values if available, otherwise calculate)
        let distanceFromLandmark: String
        let landmark: String
        if let distanceKm = apiModel.location.distanceToLandmarkKm {
            distanceFromLandmark = String(format: "%.2f", distanceKm)
            landmark = apiModel.location.landmark ?? "Landmark"
        } else if let mapLat = apiModel.location.mapLat,
            let mapLng = apiModel.location.mapLng
        {
            let burjKhalifa = CLLocationCoordinate2D(latitude: 25.1972, longitude: 55.2744)
            let propertyLocation = CLLocationCoordinate2D(latitude: mapLat, longitude: mapLng)
            let distance = Self.calculateDistance(from: burjKhalifa, to: propertyLocation)
            distanceFromLandmark = String(format: "%.2f", distance)
            landmark = apiModel.location.landmark ?? "Burj Khalifa"
        } else {
            distanceFromLandmark = "N/A"
            landmark = apiModel.location.landmark ?? "Landmark"
        }

        // Views count from popularity section
        let viewsCount = apiModel.popularity?.peopleViewedLifetime ?? 0

        // Funded date (extract from timeline if available)
        let fundedDate = apiModel.funding.timeline.events.first(where: { event in
            event.label.lowercased().contains("funded")
                || event.label.lowercased().contains("closed")
        }).flatMap { Self.parseDate($0.date) }

        // Current valuation from yield section
        let currentValuation =
            apiModel.yield?.currentValuation ?? apiModel.funding.totalAmount ?? 0.0

        // Average investment from funding section
        let averageInvestment =
            apiModel.funding.averageInvestment
            ?? (apiModel.funding.investors > 0 && apiModel.funding.fundedAmount > 0
                ? apiModel.funding.fundedAmount / Double(apiModel.funding.investors) : 5000.0)

        // Annual gross yield from financials (use rental return percentage, not monetary amount)
        let annualGrossYield =
            apiModel.financials.annualRentalReturn ?? apiModel.financials.rentalReturn ?? 0.0

        // Estimated capital appreciation from financials or funding
        let estimatedCapitalAppreciation =
            apiModel.financials.annualValueGrowth ?? apiModel.funding.valueGrowth ?? 0.0

        // Investor portfolio (not in API, set to nil)
        let investorPortfolio: InvestorPortfolio? = nil

        // Call memberwise initializer with all mapped values
        self.init(
            id: id,
            name: name,
            location: location,
            images: images,
            price: price,
            currency: currency,
            investmentType: investmentType,
            fundingStatus: fundingStatus,
            keyMetrics: keyMetrics,
            documents: documents,
            timeline: timeline,
            exitStrategy: exitStrategy,
            description: description,
            highlights: finalHighlights,
            propertyType: propertyType,
            status: status,
            size: size,
            distanceFromLandmark: distanceFromLandmark,
            landmark: landmark,
            viewsCount: viewsCount,
            fundedDate: fundedDate,
            currentValuation: currentValuation,
            averageInvestment: averageInvestment,
            annualGrossYield: annualGrossYield,
            estimatedCapitalAppreciation: estimatedCapitalAppreciation,
            discountToValuation: currentValuation > price && price > 0
                ? ((currentValuation - price) / currentValuation) * 100.0
                : nil,
            investorPortfolio: investorPortfolio
        )
    }

    /// Parse date string in YYYY-MM-DD format
    private static func parseDate(_ dateString: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(identifier: "UTC")
        return formatter.date(from: dateString)
    }

    /// Creates PropertyDetailsModel from PropertyDetailsAPIResponse (New API Contract)
    /// Maps new API response structure with polygon coordinates
    init(from apiModel: PropertyDetailsAPIResponse) {
        // Convert string ID to UUID
        guard let id = UUID(uuidString: apiModel.id) else {
            print(
                "❌ PropertyDetailsModel+API: Failed to convert property ID '\(apiModel.id)' to UUID"
            )
            fatalError(
                "Invalid property ID format: \(apiModel.id). Property ID must be a valid UUID string."
            )
        }

        // Map name from title
        let name = apiModel.title

        // Map location (extract from title or use default)
        let location: String
        if let commaIndex = apiModel.title.lastIndex(of: ",") {
            location = String(apiModel.title[apiModel.title.index(after: commaIndex)...]).trimmingCharacters(in: .whitespaces)
        } else {
            location = "Dubai"
        }

        // Map images - not available in new API structure, use empty array
        let images: [String] = []

        // Map price
        let price = apiModel.price

        // Currency is always AED for UAE properties
        let currency = "AED"

        // Map investment type - infer from metrics
        let investmentType: InvestmentType
        if apiModel.expFiveYearReturn > 0.5 {
            investmentType = .capitalAppreciation
        } else if apiModel.expFiveYearReturn > 0.3 {
            investmentType = .balanced
        } else {
            investmentType = .highYield
        }

        // Map funding status
        let percentageFunded = apiModel.funded * 100.0
        
        // Calculate days left - not available in new API, use 0
        let daysLeft = 0

        let fundingStatus = FundingStatus(
            currentInvestors: apiModel.investors ?? 0,
            targetInvestors: apiModel.investors ?? 0,
            percentageFunded: percentageFunded,
            daysLeft: daysLeft,
            totalInvestors: apiModel.investors
        )

        // Map key metrics
        let expectedReturn = apiModel.expFiveYearReturn * 100.0  // Convert to percentage
        
        // Calculate price per share (simplified)
        let pricePerShare = apiModel.investors.map { investors in
            investors > 0 ? apiModel.price / Double(investors) : 0.0
        } ?? 0.0

        // Calculate total shares (simplified)
        let totalShares = Int(apiModel.price / max(pricePerShare, 1.0))

        // Min investment (use average or default)
        let minInvestment = apiModel.investors.map { investors in
            investors > 0 ? apiModel.price / Double(investors) : 5000.0
        } ?? 5000.0

        let keyMetrics = KeyMetrics(
            expectedReturn: expectedReturn,
            rentalYield: 0.0,  // Not available in new API
            netRoi: 0.0,  // Not available in new API
            growthRate: 0.0,  // Not available in new API
            pricePerShare: pricePerShare,
            totalShares: totalShares,
            minInvestment: minInvestment,
            currency: "AED"
        )

        // Map documents - not available in new API structure
        let documents: [PropertyDocument] = []

        // Map timeline - not available in new API structure
        let timeline: [PropertyTimeline] = []

        // Map exit strategy
        let exitStrategy = ExitStrategy(
            strategy: "5 Year Exit Strategy",
            years: 5,
            targetReturn: apiModel.expFiveYearReturn * 100.0,
            description: "Long-term hold strategy focusing on rental income accumulation with strategic exit timing"
        )

        // Map description
        let description = apiModel.description

        // Map highlights - not available in new API structure
        let highlights: [String] = []

        // Map property type
        let propertyType: String
        if let bedrooms = apiModel.bedrooms {
            if bedrooms == 0 {
                propertyType = "Studio"
            } else {
                propertyType = "\(bedrooms)BR"
            }
        } else {
            propertyType = "Property"
        }

        // Map status
        let status = apiModel.objectStatus.capitalized

        // Map size (area is in sq ft)
        let size = apiModel.area

        // Map distance from landmark
        let distanceFromLandmark: String
        if apiModel.landmark.distance > 0 {
            distanceFromLandmark = String(format: "%.2f", apiModel.landmark.distance)
        } else {
            distanceFromLandmark = "N/A"
        }
        let landmark = apiModel.landmark.name

        // Views count - not available in new API structure
        let viewsCount = 0

        // Funded date - not available in new API structure
        let fundedDate: Date? = nil

        // Current valuation - use price
        let currentValuation = apiModel.price

        // Average investment
        let averageInvestment = apiModel.investors.map { investors in
            investors > 0 ? apiModel.price / Double(investors) : 5000.0
        } ?? 5000.0

        // Annual gross yield - not available in new API structure
        let annualGrossYield = 0.0

        // Estimated capital appreciation - not available in new API structure
        let estimatedCapitalAppreciation = 0.0

        // Investor portfolio - not available in new API structure
        let investorPortfolio: InvestorPortfolio? = nil

        // Call memberwise initializer with all mapped values
        self.init(
            id: id,
            name: name,
            location: location,
            images: images,
            price: price,
            currency: currency,
            investmentType: investmentType,
            fundingStatus: fundingStatus,
            keyMetrics: keyMetrics,
            documents: documents,
            timeline: timeline,
            exitStrategy: exitStrategy,
            description: description,
            highlights: highlights,
            propertyType: propertyType,
            status: status,
            size: size,
            distanceFromLandmark: distanceFromLandmark,
            landmark: landmark,
            viewsCount: viewsCount,
            fundedDate: fundedDate,
            currentValuation: currentValuation,
            averageInvestment: averageInvestment,
            annualGrossYield: annualGrossYield,
            estimatedCapitalAppreciation: estimatedCapitalAppreciation,
            discountToValuation: currentValuation > price && price > 0
                ? ((currentValuation - price) / currentValuation) * 100.0
                : nil,
            investorPortfolio: investorPortfolio
        )
    }

    /// Calculate distance between two coordinates in kilometers
    private static func calculateDistance(
        from coord1: CLLocationCoordinate2D, to coord2: CLLocationCoordinate2D
    ) -> Double {
        let location1 = CLLocation(latitude: coord1.latitude, longitude: coord1.longitude)
        let location2 = CLLocation(latitude: coord2.latitude, longitude: coord2.longitude)
        return location1.distance(from: location2) / 1000.0  // Convert meters to kilometers
    }
}
