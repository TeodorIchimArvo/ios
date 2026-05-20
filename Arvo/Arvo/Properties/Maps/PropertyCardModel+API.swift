//
//  PropertyCardModel+API.swift
//  Arvo
//
//  Created by Farid Shabonov on 15.01.2025.
//

import CoreLocation
import DesignSystem
import Foundation
import Networking

extension PropertyCardModel {
    /// Creates PropertyCardModel from PropertyCardAPI. Returns `nil` when
    /// the API ships a row with a malformed UUID — the lenient list flow
    /// then drops the row instead of crashing the app.
    init?(from apiModel: PropertyCardAPI) {
        guard let id = UUID(uuidString: apiModel.id) else { return nil }

        // Map coordinates (specs is now optional)
        let lat = apiModel.specs?.coords?.lat ?? 0.0
        let lng = apiModel.specs?.coords?.lng ?? 0.0
        let coordinate = CLLocationCoordinate2D(latitude: lat, longitude: lng)

        // Map title
        let title = apiModel.title

        // Build specifications string from API data
        var specsComponents: [String] = []

        // Bedrooms
        if let bedrooms = apiModel.specs?.bedrooms {
            if bedrooms == 0 {
                specsComponents.append("Studio")
            } else {
                specsComponents.append("\(bedrooms) Bed")
            }
        }

        // Status (rented/available)
        if let rented = apiModel.rented {
            specsComponents.append(rented ? "Rented" : "Available")
        } else {
            // Fallback to status field
            let statusText = apiModel.status.replacingOccurrences(of: "_", with: " ").capitalized
            specsComponents.append(statusText)
        }

        // Area
        if let sizeSqFt = apiModel.specs?.sizeSqFt {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.groupingSeparator = ","
            if let formattedSize = formatter.string(from: NSNumber(value: sizeSqFt)) {
                specsComponents.append("\(formattedSize) Sq Ft.")
            } else {
                specsComponents.append("\(Int(sizeSqFt)) Sq Ft.")
            }
        } else if let sizeSqm = apiModel.specs?.sizeSqm {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.groupingSeparator = ","
            if let formattedSize = formatter.string(from: NSNumber(value: sizeSqm)) {
                specsComponents.append("\(formattedSize) sqm")
            } else {
                specsComponents.append("\(Int(sizeSqm)) sqm")
            }
        }

        let specifications = specsComponents.joined(separator: " | ")

        // Map location (city only, area removed from API)
        let location = apiModel.specs?.city ?? "Dubai"

        // Map price
        let price = apiModel.priceAed ?? 0.0

        // Map property type from specs.type
        let propertyType: PropertyType = if let typeString = apiModel.specs?.type {
            switch typeString.lowercased() {
            case "studio":
                .apartment
            case "1br", "1 br", "1-bedroom":
                .apartment
            case "2br", "2 br", "2-bedroom":
                .apartment
            case "3br", "3 br", "3-bedroom":
                .apartment
            case "penthouse":
                .penthouse
            case "villa":
                .villa
            case "townhouse":
                .townhouse
            default:
                .apartment
            }
        } else {
            .apartment
        }

        // Format metrics as strings
        let yieldFormatter = NumberFormatter()
        yieldFormatter.numberStyle = .decimal
        yieldFormatter.maximumFractionDigits = 2
        yieldFormatter.minimumFractionDigits = 2

        // Net Rental Yield (grossYield or rentalReturn) - metrics is now optional
        let netRentalYield = if let grossYield = apiModel.metrics?.grossYield {
            "\(yieldFormatter.string(from: NSNumber(value: grossYield)) ?? String(format: "%.2f", grossYield))%"
        } else if let rentalReturn = apiModel.metrics?.rentalReturn {
            "\(yieldFormatter.string(from: NSNumber(value: rentalReturn)) ?? String(format: "%.2f", rentalReturn))%"
        } else {
            "0.00%"
        }

        // Capital Appreciation (priceGrowth or annualExpectedAppreciation) - metrics is now optional
        let capitalAppreciation = if let priceGrowth = apiModel.metrics?.priceGrowth {
            "\(yieldFormatter.string(from: NSNumber(value: priceGrowth)) ?? String(format: "%.2f", priceGrowth))%"
        } else if let annualAppreciation = apiModel.metrics?.annualExpectedAppreciation {
            "\(yieldFormatter.string(from: NSNumber(value: annualAppreciation)) ?? String(format: "%.2f", annualAppreciation))%"
        } else {
            "0.00%"
        }

        // Five Year Return - metrics is now optional
        let fiveYearReturn = if let fiveYearReturnValue = apiModel.metrics?.fiveYearReturn {
            "\(yieldFormatter.string(from: NSNumber(value: fiveYearReturnValue)) ?? String(format: "%.2f", fiveYearReturnValue))%"
        } else {
            "0.00%"
        }

        // Map funding percentage
        let fundingPercentage = apiModel.funding.percent

        // Map funding status text
        let fundingStatusText = if apiModel.funding.percent >= 100.0 {
            "funded"
        } else if apiModel.funding.percent > 0 {
            "funding"
        } else {
            "available"
        }

        // Likes count (not in API, default to 0)
        let likesCount = 0

        // Map images from API
        // Keep imageNames empty for backward compatibility
        let imageNames: [String] = []

        // Map image URLs from API
        var imageURLs: [String] = []
        if let heroImage = apiModel.media.heroImage, !heroImage.isEmpty {
            imageURLs.append(heroImage)
        }
        // Note: API has imagesCount but not full images array in list endpoint
        // Full images will be available in details endpoint
        // If API provides multiple images in future, append them here

        // Map investment strategy (array of strings to enum) - now optional
        // API returns array like ["capital_appreciation", "balanced", "high_yield"]
        // Map first strategy or default to balanced
        let investmentStrategy: InvestmentStrategy = if let firstStrategy = apiModel.investmentStrategy?.first {
            switch firstStrategy.lowercased() {
            case "capital_appreciation", "capital appreciation", "high growth":
                .capitalAppreciation
            case "high_yield", "high yield":
                .highYield
            case "balanced":
                .balanced
            default:
                .balanced
            }
        } else {
            .balanced
        }

        // Map distance from Burj Khalifa
        // Calculate distance if coordinates are available, otherwise use default
        let distanceFromBurjKhalifa: String
        if let coords = apiModel.specs?.coords {
            let burjKhalifa = CLLocationCoordinate2D(latitude: 25.1972, longitude: 55.2744)
            let propertyLocation = CLLocationCoordinate2D(
                latitude: coords.lat, longitude: coords.lng
            )
            let distance = Self.calculateDistance(from: burjKhalifa, to: propertyLocation)
            let distanceKm = String(format: "%.2f", distance)
            distanceFromBurjKhalifa = "\(distanceKm) km away from Burj Khalifa"
        } else {
            distanceFromBurjKhalifa = "Distance not available"
        }

        // Features - not available in list API, use empty array
        // Full features/amenities will be available in details endpoint
        let features: [String] = []

        // Call designated initializer with all mapped values
        self.init(
            id: id,
            coordinate: coordinate,
            title: title,
            specifications: specifications,
            location: location,
            price: price,
            type: propertyType,
            netRentalYield: netRentalYield,
            capitalAppreciation: capitalAppreciation,
            fiveYearReturn: fiveYearReturn,
            fundingPercentage: fundingPercentage,
            fundingStatusText: fundingStatusText,
            likesCount: likesCount,
            imageNames: imageNames,
            imageURLs: imageURLs,
            features: features,
            investmentStrategy: investmentStrategy,
            distanceFromBurjKhalifa: distanceFromBurjKhalifa,
            apiSource: .supabaseEdge
        )
    }

    /// Creates PropertyCardModel from PropertyDetailsAPIResponse (V2 API).
    /// Returns `nil` when the API ships a row with a malformed UUID so a
    /// single bad row in production never crashes the home feed.
    init?(from apiModel: PropertyDetailsAPIResponse) {
        guard let id = UUID(uuidString: apiModel.id) else { return nil }

        // Use center coordinate for single-point operations
        let coordinate = apiModel.centerCoordinate

        // Store polygon coordinates for map rendering
        let polygonCoordinates = apiModel.hasValidPolygon ? apiModel.polygonCoordinates : nil

        // Map title
        let title = apiModel.title

        // Build specifications string from API data
        var specsComponents: [String] = []

        // Bedrooms
        if let bedrooms = apiModel.bedrooms {
            if bedrooms == 0 {
                specsComponents.append("Studio")
            } else {
                specsComponents.append("\(bedrooms) Bed")
            }
        }

        // Status (objectStatus: "rented" or "sold")
        let statusText = apiModel.objectStatus.capitalized
        specsComponents.append(statusText)

        // Area
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        if let formattedArea = formatter.string(from: NSNumber(value: apiModel.area)) {
            specsComponents.append("\(formattedArea) Sq Ft.")
        } else {
            specsComponents.append("\(Int(apiModel.area)) Sq Ft.")
        }

        let specifications = specsComponents.joined(separator: " | ")

        // Map location (extract from title or use default)
        // Title format: "1 Bed in Bloom Towers, Jumeirah Village Circle"
        let location = if let commaIndex = title.lastIndex(of: ",") {
            String(title[title.index(after: commaIndex)...]).trimmingCharacters(in: .whitespaces)
        } else {
            "Dubai"
        }

        // Map price
        let price = apiModel.price

        // Map property type from bedrooms
        let propertyType: PropertyType = if let bedrooms = apiModel.bedrooms {
            if bedrooms == 0 {
                .apartment // Studio
            } else if bedrooms <= 2 {
                .apartment
            } else {
                .apartment
            }
        } else {
            .apartment
        }

        // Format metrics as strings
        let yieldFormatter = NumberFormatter()
        yieldFormatter.numberStyle = .decimal
        yieldFormatter.maximumFractionDigits = 2
        yieldFormatter.minimumFractionDigits = 2

        // Net Rental Yield - not directly available, use 0 or calculate from expFiveYearReturn
        // For now, use a placeholder since API doesn't provide this directly
        let netRentalYield = "0.00%"

        // Capital Appreciation - not directly available, use 0
        let capitalAppreciation = "0.00%"

        // Five Year Return
        let fiveYearReturn = "\(yieldFormatter.string(from: NSNumber(value: apiModel.expFiveYearReturn * 100)) ?? String(format: "%.2f", apiModel.expFiveYearReturn * 100))%"

        // Map funding percentage (funded is 0.0 to 1.0)
        let fundingPercentage = apiModel.funded * 100.0

        // Map funding status text based on status field
        let fundingStatusText: String = switch apiModel.status {
        case "available":
            "available"
        case "funded_processing":
            "funding"
        case "funded_closed":
            "funded"
        case "exited":
            "exited"
        default:
            apiModel.status.replacingOccurrences(of: "_", with: " ")
        }

        // Likes count (not in API, default to 0)
        let likesCount = 0

        // Map images from PropertyDetailsAPIResponse
        // Use images array if available, otherwise empty array
        let imageNames: [String] = []
        let imageURLs: [String] = apiModel.images ?? []

        // Map investment strategy. Shared with the backend-core mapping
        // so the three filter chips classify cards identically across
        // sources.
        let investmentStrategy = Self.strategy(forExpFiveYearReturn: apiModel.expFiveYearReturn)

        // Map distance from landmark
        // Use API-provided distance if available, otherwise calculate from coordinates
        let distanceFromBurjKhalifa: String
        if apiModel.landmark.distance > 0 {
            let distanceKm = String(format: "%.2f", apiModel.landmark.distance)
            distanceFromBurjKhalifa = "\(distanceKm) km away from \(apiModel.landmark.name)"
        } else if apiModel.hasValidPolygon {
            let burjKhalifa = CLLocationCoordinate2D(latitude: 25.1972, longitude: 55.2744)
            let distance = Self.calculateDistance(from: burjKhalifa, to: apiModel.centerCoordinate)
            let distanceKm = String(format: "%.2f", distance)
            distanceFromBurjKhalifa = "\(distanceKm) km away from Burj Khalifa"
        } else {
            distanceFromBurjKhalifa = "Distance not available"
        }

        // Features - not available in new API structure
        let features: [String] = []

        // Handle exited property data
        let exitedData: ExitedPropertyData?
        if
            apiModel.status == "exited",
            let propertyCost = apiModel.propertyCost,
            let dateString = apiModel.date,
            let propertySalesPrice = apiModel.propertySalesPrice,
            let salesDateString = apiModel.salesDate,
            let rentPaid = apiModel.rentPaid,
            let totalReturn = apiModel.totalReturn {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy-MM-dd"
            dateFormatter.timeZone = TimeZone(identifier: "UTC")

            if
                let date = dateFormatter.date(from: dateString),
                let salesDate = dateFormatter.date(from: salesDateString) {
                exitedData = ExitedPropertyData(
                    propertyCost: propertyCost,
                    date: date,
                    propertySalesPrice: propertySalesPrice,
                    salesDate: salesDate,
                    rentPaid: rentPaid,
                    totalReturn: totalReturn
                )
            } else {
                exitedData = nil
            }
        } else {
            exitedData = nil
        }

        // Call designated initializer with all mapped values
        self.init(
            id: id,
            coordinate: coordinate,
            polygonCoordinates: polygonCoordinates,
            title: title,
            specifications: specifications,
            location: location,
            price: price,
            type: propertyType,
            netRentalYield: netRentalYield,
            capitalAppreciation: capitalAppreciation,
            fiveYearReturn: fiveYearReturn,
            fundingPercentage: fundingPercentage,
            fundingStatusText: fundingStatusText,
            likesCount: likesCount,
            imageNames: imageNames,
            imageURLs: imageURLs,
            features: features,
            investmentStrategy: investmentStrategy,
            distanceFromBurjKhalifa: distanceFromBurjKhalifa,
            exitedData: exitedData,
            apiSource: .supabaseEdge
        )
    }

    /// Creates `PropertyCardModel` from a `BackendCorePropertyListItem`.
    ///
    /// Falls back to safe defaults when fields are missing. If the API item
    /// has no `id` (or its `id` is not a valid UUID) the card is given a
    /// fresh `UUID()` so the property still renders — at the cost of click /
    /// view tracking continuity across refreshes. Returns `nil` only when
    /// there is literally nothing usable (no title, no price, no location).
    init?(fromBackendCore item: BackendCorePropertyListItem) {
        // Strict guards: an item must carry a real UUID, real coordinates,
        // a non-empty title, and a non-zero price. The lenient outer
        // decoder already drops rows that fail to decode at all — this is
        // the next layer of defence so we never plant a card on top of
        // Burj Khalifa or render a row with a synthesised UUID that
        // changes on every refresh.
        guard let parsedId = UUID(uuidString: item.id) else { return nil }
        guard let coordinate = Self.coordinate(from: item) else { return nil }
        guard let title = item.title, !title.isEmpty else { return nil }
        guard let price = item.purchasePrice?.displayAmount, price > 0 else { return nil }

        let specifications = Self.specifications(from: item)
        let resolvedLocation = item.location?.city ?? "Dubai"
        let fundingPercentage = Self.fundingPercentage(from: item.funded)
        let fundingStatusText = Self.fundingStatusText(from: item.status)
        let resolvedImageURLs = Self.imageURLs(from: item)
        let distanceText = Self.distanceText(for: coordinate)
        let yieldPercent = Self.formattedPercent(from: item.projectedAnnualRentalReturnPct)
        let valueGrowthPercent = Self.formattedPercent(from: item.location?.area?.projectedAnnualValueGrowthPct)
        let strategy = Self.investmentStrategy(
            yieldPct: item.projectedAnnualRentalReturnPct,
            growthPct: item.location?.area?.projectedAnnualValueGrowthPct
        )

        self.init(
            id: parsedId,
            coordinate: coordinate,
            polygonCoordinates: nil,
            title: title,
            specifications: specifications,
            location: resolvedLocation,
            price: price,
            type: .apartment,
            netRentalYield: yieldPercent,
            capitalAppreciation: valueGrowthPercent,
            fiveYearReturn: "0.00%",
            fundingPercentage: fundingPercentage,
            fundingStatusText: fundingStatusText,
            likesCount: 0,
            imageNames: [],
            imageURLs: resolvedImageURLs,
            features: [],
            investmentStrategy: strategy,
            distanceFromBurjKhalifa: distanceText,
            exitedData: nil,
            apiSource: .backendCore
        )
    }

    // MARK: - BackendCore mapping helpers

    /// Returns the property's real coordinate, or `nil` when the backend
    /// did not ship `location.coords`. Callers reject items without
    /// coordinates so the map layer never clusters them on top of the
    /// landmark fallback.
    private static func coordinate(from item: BackendCorePropertyListItem) -> CLLocationCoordinate2D? {
        guard let lat = item.location?.coords?.lat, let lng = item.location?.coords?.lng else {
            return nil
        }
        return CLLocationCoordinate2D(latitude: lat, longitude: lng)
    }

    private static func specifications(from item: BackendCorePropertyListItem) -> String {
        var components: [String] = []
        if let bedrooms = item.bedrooms {
            components.append(bedrooms == 0 ? "Studio" : "\(bedrooms) Bed")
        }
        if let rawStatus = item.status, !rawStatus.isEmpty {
            components.append(rawStatus.replacingOccurrences(of: "_", with: " ").capitalized)
        }
        if let sizeText = formattedSize(from: item) {
            components.append(sizeText)
        }
        return components.joined(separator: " | ")
    }

    private static func formattedSize(from item: BackendCorePropertyListItem) -> String? {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        if let sizeSqFt = item.sizeSqFt {
            let value = formatter.string(from: NSNumber(value: sizeSqFt)) ?? String(Int(sizeSqFt))
            return "\(value) Sq Ft."
        }
        if let sizeSqm = item.sizeSqm {
            let sqFt = sizeSqm * 10.7639104
            let value = formatter.string(from: NSNumber(value: sqFt)) ?? String(Int(sqFt))
            return "\(value) Sq Ft."
        }
        return nil
    }

    private static func fundingPercentage(from funded: Double?) -> Double {
        guard let funded else { return 0.0 }
        if funded >= 0.0, funded <= 1.0 {
            return funded * 100.0
        }
        return funded
    }

    private static func fundingStatusText(from status: String?) -> String {
        switch status?.lowercased() {
        case "available": "available"
        case "funded_processing": "funding"
        case "funded_closed": "funded"
        case "exited": "exited"
        case .none: "available"
        case let .some(raw) where raw.isEmpty: "available"
        case let .some(raw):
            raw.replacingOccurrences(of: "_", with: " ")
        }
    }

    private static func imageURLs(from item: BackendCorePropertyListItem) -> [String] {
        item.images?.compactMap(\.url).filter { !$0.isEmpty } ?? []
    }

    private static func formattedPercent(from raw: Double?) -> String {
        guard let raw else { return "0.00%" }
        // Backend sends a fraction (0…1) when value is small; treat ≥ 1 as already a percent.
        let percent = (raw >= 0.0 && raw <= 1.0) ? raw * 100.0 : raw
        return String(format: "%.2f%%", percent)
    }

    /// Picks the home-screen strategy bucket for a backend-core card from
    /// its projected metrics. Synthesises an effective five-year-return
    /// fraction from the annual yield and value-growth percentages and
    /// feeds it through the same `> 0.5` / `> 0.3` thresholds the Edge
    /// mapping at `init?(from: PropertyDetailsAPIResponse)` uses, so the
    /// three filter chips classify cards consistently across sources.
    private static func investmentStrategy(yieldPct: Double?, growthPct: Double?) -> InvestmentStrategy {
        let yield = percentValue(from: yieldPct) // 0-100
        let growth = percentValue(from: growthPct) // 0-100
        let fiveYearReturnFraction = (yield + growth) * 5 / 100.0
        return Self.strategy(forExpFiveYearReturn: fiveYearReturnFraction)
    }

    /// Shared Edge-style mapping from the canonical `expFiveYearReturn`
    /// fraction to a strategy chip. Used by both Edge and backend-core
    /// paths so the home feed never disagrees with itself.
    static func strategy(forExpFiveYearReturn expFiveYearReturn: Double) -> InvestmentStrategy {
        if expFiveYearReturn > 0.5 {
            return .capitalAppreciation
        }
        if expFiveYearReturn > 0.3 {
            return .balanced
        }
        return .highYield
    }

    private static func percentValue(from raw: Double?) -> Double {
        guard let raw else { return 0 }
        return (raw >= 0 && raw <= 1) ? raw * 100.0 : raw
    }

    private static func distanceText(for coordinate: CLLocationCoordinate2D) -> String {
        let burjKhalifa = CLLocationCoordinate2D(latitude: 25.1972, longitude: 55.2744)
        let distance = calculateDistance(from: burjKhalifa, to: coordinate)
        return "\(String(format: "%.2f", distance)) km away from Burj Khalifa"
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
}
