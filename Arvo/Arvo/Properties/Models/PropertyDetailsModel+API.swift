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
    /// Creates PropertyDetailsModel from PropertyDetailsAPI. Returns `nil`
    /// when the API ships a malformed UUID instead of crashing the app —
    /// callers fall back to mock data when this happens.
    init?(from apiModel: PropertyDetailsAPI) {
        guard let id = UUID(uuidString: apiModel.id) else {
            print(
                "❌ PropertyDetailsModel+API: Failed to convert property ID '\(apiModel.id)' to UUID"
            )
            return nil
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
        if
            let firstUpcomingEvent = apiModel.funding.timeline.events.first(where: { event in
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
            targetInvestors: apiModel.funding.investors, // API doesn't have target, use current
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
                        } else if
                            titleLower.contains("valuation")
                            || titleLower.contains("appraisal") {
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
                        )
                    )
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

                    if
                        let inProgressIdx = firstInProgressIndex,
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
                    if
                        let firstFuture = sortedEvents.first(where: { $0.date > Date() }),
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
                    )
                )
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
        let propertyType = if let bedrooms = apiModel.bedrooms {
            if bedrooms == 0 {
                "Studio"
            } else {
                "\(bedrooms)BR"
            }
        } else {
            "Property"
        }

        // Map status
        let status: String = if let rented = apiModel.rented {
            rented ? "Rented" : "Available"
        } else {
            apiModel.status.replacingOccurrences(of: "_", with: " ").capitalized
        }

        // Map size (in sq. ft.)
        let size = apiModel.sizeSqFt ?? (apiModel.sizeSqm.map { $0 * 10.764 }) ?? 0.0

        // Map distance from landmark (use API values if available, otherwise calculate)
        let distanceFromLandmark: String
        let landmark: String
        if let distanceKm = apiModel.location.distanceToLandmarkKm {
            distanceFromLandmark = String(format: "%.2f", distanceKm)
            landmark = apiModel.location.landmark ?? "Landmark"
        } else if
            let mapLat = apiModel.location.mapLat,
            let mapLng = apiModel.location.mapLng {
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

    /// Creates PropertyDetailsModel from PropertyDetailsAPIResponse (V2).
    /// Returns `nil` when the API ships a malformed UUID instead of
    /// crashing the app — the detail screen drops back to mock data.
    init?(from apiModel: PropertyDetailsAPIResponse) {
        guard let id = UUID(uuidString: apiModel.id) else {
            print(
                "❌ PropertyDetailsModel+API: Failed to convert property ID '\(apiModel.id)' to UUID"
            )
            return nil
        }

        // Map name from title
        let name = apiModel.title

        // Map location (extract from title or use default)
        let location = if let commaIndex = apiModel.title.lastIndex(of: ",") {
            String(apiModel.title[apiModel.title.index(after: commaIndex)...]).trimmingCharacters(in: .whitespaces)
        } else {
            "Dubai"
        }

        // Map images - not available in new API structure, use empty array
        let images: [String] = []

        // Map price
        let price = apiModel.price

        // Currency is always AED for UAE properties
        let currency = "AED"

        // Map investment type - infer from metrics
        let investmentType: InvestmentType = if apiModel.expFiveYearReturn > 0.5 {
            .capitalAppreciation
        } else if apiModel.expFiveYearReturn > 0.3 {
            .balanced
        } else {
            .highYield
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
        let expectedReturn = apiModel.expFiveYearReturn * 100.0 // Convert to percentage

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
            rentalYield: 0.0, // Not available in new API
            netRoi: 0.0, // Not available in new API
            growthRate: 0.0, // Not available in new API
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
        let propertyType = if let bedrooms = apiModel.bedrooms {
            if bedrooms == 0 {
                "Studio"
            } else {
                "\(bedrooms)BR"
            }
        } else {
            "Property"
        }

        // Map status
        let status = apiModel.objectStatus.capitalized

        // Map size (area is in sq ft)
        let size = apiModel.area

        // Map distance from landmark
        let distanceFromLandmark = if apiModel.landmark.distance > 0 {
            String(format: "%.2f", apiModel.landmark.distance)
        } else {
            "N/A"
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
    )
        -> Double {
        let location1 = CLLocation(latitude: coord1.latitude, longitude: coord1.longitude)
        let location2 = CLLocation(latitude: coord2.latitude, longitude: coord2.longitude)
        return location1.distance(from: location2) / 1000.0 // Convert meters to kilometers
    }

    /// Creates `PropertyDetailsModel` from a `BackendCorePropertyDetails`
    /// payload (`GET /properties/{id}` on the Arvo backend-core).
    /// `fallbackId` is the UUID the caller asked the backend for — if the
    /// backend echoes back a malformed `id` field we still render under
    /// the stable id the user navigated to.
    init(fromBackendCore item: BackendCorePropertyDetails, fallbackId: UUID) {
        let resolvedId = UUID(uuidString: item.id) ?? fallbackId
        let name = item.title ?? "Property"
        let location = item.location?.city ?? "Dubai"

        let price = item.purchasePrice?.displayAmount ?? 0
        let currency = item.purchasePrice?.currency ?? "AED"

        let yieldRaw = item.projectedAnnualRentalReturnPct ?? 0
        let annualGrossYield = (yieldRaw >= 0 && yieldRaw <= 1) ? yieldRaw * 100.0 : yieldRaw
        let growthRaw = item.location?.area?.projectedAnnualValueGrowthPct ?? 0
        let estimatedCapitalAppreciation = (growthRaw >= 0 && growthRaw <= 1) ? growthRaw * 100.0 : growthRaw

        let investmentType: InvestmentType = if estimatedCapitalAppreciation >= 8 {
            .capitalAppreciation
        } else if annualGrossYield >= 6 {
            .highYield
        } else {
            .balanced
        }

        let fundedPct = (item.funded ?? 0) <= 1.0 ? (item.funded ?? 0) * 100.0 : (item.funded ?? 0)
        let fundingStatus = FundingStatus(
            currentInvestors: item.investors ?? 0,
            targetInvestors: item.investors ?? 0,
            percentageFunded: fundedPct,
            daysLeft: 0,
            totalInvestors: item.investors
        )

        let keyMetrics = KeyMetrics(
            expectedReturn: annualGrossYield * 5,
            rentalYield: annualGrossYield,
            netRoi: annualGrossYield,
            growthRate: estimatedCapitalAppreciation,
            pricePerShare: 0,
            totalShares: 0,
            minInvestment: 5000,
            currency: currency
        )

        let exitStrategy = ExitStrategy(
            strategy: "5 Year Exit Strategy",
            years: 5,
            targetReturn: annualGrossYield * 5,
            description: "Long-term hold strategy focusing on rental income accumulation with strategic exit timing"
        )

        let propertyType: String = if let bedrooms = item.bedrooms {
            bedrooms == 0 ? "Studio" : "\(bedrooms)BR"
        } else {
            "Property"
        }

        let images = item.images?.compactMap(\.url).filter { !$0.isEmpty } ?? []

        // Distance to Burj Khalifa from the property coordinates the backend
        // returned. Falls back to "N/A" only when the response truly has no
        // coords (every item we have seen so far ships them).
        let distanceFromLandmark: String
        if let lat = item.location?.coords?.lat, let lng = item.location?.coords?.lng {
            let propertyLocation = CLLocation(latitude: lat, longitude: lng)
            let burjKhalifa = CLLocation(latitude: 25.1972, longitude: 55.2744)
            let kilometres = propertyLocation.distance(from: burjKhalifa) / 1000.0
            distanceFromLandmark = String(format: "%.2f", kilometres)
        } else {
            distanceFromLandmark = "N/A"
        }

        self.init(
            id: resolvedId,
            name: name,
            location: location,
            images: images,
            price: price,
            currency: currency,
            investmentType: investmentType,
            fundingStatus: fundingStatus,
            keyMetrics: keyMetrics,
            documents: [],
            timeline: [],
            exitStrategy: exitStrategy,
            description: item.longDescription ?? "",
            highlights: [],
            propertyType: propertyType,
            status: item.status?.capitalized ?? "Available",
            size: item.sizeSqFt ?? 0,
            distanceFromLandmark: distanceFromLandmark,
            landmark: "Burj Khalifa",
            viewsCount: 0,
            fundedDate: nil,
            currentValuation: price,
            averageInvestment: 5000,
            annualGrossYield: annualGrossYield,
            estimatedCapitalAppreciation: estimatedCapitalAppreciation,
            discountToValuation: nil,
            investorPortfolio: nil
        )
    }
}
