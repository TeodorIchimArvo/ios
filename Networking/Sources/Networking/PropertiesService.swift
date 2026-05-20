//
//  PropertiesService.swift
//  Networking
//
//  Created by Farid Shabonov on 15.01.2025.
//

import Foundation
import Supabase

/// Service for fetching properties from the API
@MainActor
public class PropertiesService: ObservableObject {
    public static let shared = PropertiesService()

    /// Enable verbose logging to see request/response details for successful requests
    public static var verboseLogging: Bool = false

    // MARK: - Mock Data Configuration

    /// When true, 4 mock scenario properties are appended to the real API response
    /// Set to false when done testing
    // Mock scenarios are only merged into the list/detail flows in DEBUG
    // builds; in production the toggle defaults to `false` so end users
    // never see the four built-in scenarios. QA can still flip it on a
    // shipped build by setting the property directly if needed.
    #if DEBUG
    public var appendMockData: Bool = true
    #else
    public var appendMockData: Bool = false
    #endif

    /// Fixed UUIDs for the 4 mock properties — each maps to a different scenario
    private let mockPropertyScenarios: [(id: String, scenario: MockScenario)] = [
        ("00000000-0000-0000-0000-000000000001", .notFundedNotInvested),
        ("00000000-0000-0000-0000-000000000002", .notFundedInvested),
        ("00000000-0000-0000-0000-000000000003", .fundedNotInvested),
        ("00000000-0000-0000-0000-000000000004", .fundedInvested),
    ]

    /// 4 scenarios covering funded/not-funded x invested/not-invested
    public enum MockScenario {
        case notFundedInvested
        case notFundedNotInvested
        case fundedInvested
        case fundedNotInvested

        var isFundedClosed: Bool {
            switch self {
            case .fundedInvested, .fundedNotInvested: true
            case .notFundedInvested, .notFundedNotInvested: false
            }
        }

        var hasInvestments: Bool {
            switch self {
            case .fundedInvested, .notFundedInvested: true
            case .fundedNotInvested, .notFundedNotInvested: false
            }
        }

        var label: String {
            switch self {
            case .notFundedNotInvested: "Not Funded / Not Invested"
            case .notFundedInvested: "Not Funded / Invested"
            case .fundedNotInvested: "Funded / Not Invested"
            case .fundedInvested: "Funded / Invested"
            }
        }
    }

    /// Look up the scenario for a given property ID
    private func scenarioForProperty(id: String) -> MockScenario {
        mockPropertyScenarios.first(where: { $0.id == id })?.scenario ?? .notFundedNotInvested
    }

    /// Returns true if the ID belongs to one of the 4 mock properties
    private func isMockPropertyId(_ id: String) -> Bool {
        mockPropertyScenarios.contains(where: { $0.id == id })
    }

    private let supabaseManager = SupabaseClientManager.shared

    @Published public var isLoading: Bool = false
    @Published public var errorMessage: String?

    private init() {}

    // MARK: - Properties List

    /// Fetch list of properties
    /// - Returns: PropertiesListResponse containing array of PropertyCardAPI
    /// - Throws: PropertiesAPIError for various error conditions
    public func fetchPropertiesList() async throws -> PropertiesListResponse {
        isLoading = true
        errorMessage = nil

        do {
            let supabaseURL = SupabaseConfig.shared.supabaseURL
            let fullURL = "\(supabaseURL)/functions/v1/properties"

            guard let url = URL(string: fullURL) else {
                throw PropertiesAPIError.invalidURL("Invalid URL: \(fullURL)")
            }

            var request = URLRequest(url: url)
            request.httpMethod = "GET"

            // Headers prepared via EdgeFunctionsService.prepareHeaders()
            let headers = await EdgeFunctionsService.prepareHeaders(includeAuthToken: true)
            for (key, value) in headers {
                request.setValue(value, forHTTPHeaderField: key)
            }

            // Log request details (always for errors, conditionally for success)
            if Self.verboseLogging {
                logRequestDetails(request)
            }

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                // Log request details for error case
                logRequestDetails(request)
                throw PropertiesAPIError.invalidResponse("Invalid response type")
            }

            // Handle authentication errors
            if httpResponse.statusCode == 401 || httpResponse.statusCode == 403 {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Authentication required"
                let responseBody = String(data: data, encoding: .utf8)
                logRequestDetails(request)
                logResponseDetails(httpResponse, data: data)
                isLoading = false
                throw PropertiesAPIError.authenticationRequired(
                    errorMessage, statusCode: httpResponse.statusCode, responseBody: responseBody
                )
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                let responseBody = String(data: data, encoding: .utf8)
                logRequestDetails(request)
                logResponseDetails(httpResponse, data: data)
                isLoading = false
                throw PropertiesAPIError.networkError(
                    errorMessage, statusCode: httpResponse.statusCode, responseBody: responseBody
                )
            }

            // Log response details for verbose mode
            if Self.verboseLogging {
                logResponseDetails(httpResponse, data: data)
            }

            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601

            do {
                let result = try decoder.decode(PropertiesListResponse.self, from: data)
                if Self.verboseLogging, let jsonString = String(data: data, encoding: .utf8) {
                    let truncated = String(jsonString.prefix(500))
                    print("Response preview: \(truncated)...")
                }
                isLoading = false
                return result
            } catch {
                let responseBody = String(data: data, encoding: .utf8)
                logRequestDetails(request)
                logResponseDetails(httpResponse, data: data)
                isLoading = false
                throw PropertiesAPIError.decodingError(
                    error.localizedDescription, responseBody: responseBody
                )
            }
        } catch let error as PropertiesAPIError {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        } catch {
            isLoading = false
            let errorMsg = "Failed to fetch properties: \(error.localizedDescription)"
            errorMessage = errorMsg
            throw PropertiesAPIError.networkError(errorMsg, statusCode: nil, responseBody: nil)
        }
    }

    // MARK: - Properties List V2 (New API Contract)

    /// Fetch properties list using new API contract
    /// - Returns: PropertiesListResponseV2 containing array of PropertyDetailsAPIResponse
    /// - Throws: PropertiesAPIError for various error conditions
    public func fetchPropertiesListV2() async throws -> PropertiesListResponseV2 {
        isLoading = true
        errorMessage = nil

        do {
            let supabaseURL = SupabaseConfig.shared.supabaseURL
            let fullURL = "\(supabaseURL)/functions/v1/properties"

            guard let url = URL(string: fullURL) else {
                throw PropertiesAPIError.invalidURL("Invalid URL: \(fullURL)")
            }

            var request = URLRequest(url: url)
            request.httpMethod = "GET"

            // Headers prepared via EdgeFunctionsService.prepareHeaders()
            let headers = await EdgeFunctionsService.prepareHeaders(includeAuthToken: true)
            for (key, value) in headers {
                request.setValue(value, forHTTPHeaderField: key)
            }

            // Log request details (always for errors, conditionally for success)
            if Self.verboseLogging {
                logRequestDetails(request)
            }

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                // Log request details for error case
                logRequestDetails(request)
                throw PropertiesAPIError.invalidResponse("Invalid response type")
            }

            // Handle authentication errors
            if httpResponse.statusCode == 401 || httpResponse.statusCode == 403 {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Authentication required"
                let responseBody = String(data: data, encoding: .utf8)
                logRequestDetails(request)
                logResponseDetails(httpResponse, data: data)
                isLoading = false
                throw PropertiesAPIError.authenticationRequired(
                    errorMessage, statusCode: httpResponse.statusCode, responseBody: responseBody
                )
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                let responseBody = String(data: data, encoding: .utf8)
                logRequestDetails(request)
                logResponseDetails(httpResponse, data: data)
                isLoading = false
                throw PropertiesAPIError.networkError(
                    errorMessage, statusCode: httpResponse.statusCode, responseBody: responseBody
                )
            }

            // Validate response is not empty
            guard !data.isEmpty else {
                isLoading = false
                throw PropertiesAPIError.invalidResponse("Response body is empty")
            }

            // Log response details for verbose mode
            if Self.verboseLogging {
                logResponseDetails(httpResponse, data: data)
            }

            // Use unified handler to detect format and decode
            var result = try await handlePropertiesResponse(data: data, request: request, httpResponse: httpResponse)

            // Append mock scenario properties to real API data when flag is on
            if appendMockData {
                let mockItems = mockPropertiesList().data
                result = PropertiesListResponseV2(data: result.data + mockItems)
            }

            isLoading = false
            return result
        } catch let error as PropertiesAPIError {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        } catch {
            isLoading = false
            let errorMsg = "Failed to fetch properties: \(error.localizedDescription)"
            errorMessage = errorMsg
            throw PropertiesAPIError.networkError(errorMsg, statusCode: nil, responseBody: nil)
        }
    }

    // MARK: - Unified Response Handler

    /// Handle properties list response with format detection and conversion
    /// Detects V1 or V2 format and converts V1 to V2 if needed
    /// - Parameters:
    ///   - data: Response data from API
    ///   - request: Original request (for logging)
    ///   - httpResponse: HTTP response (for logging)
    /// - Returns: PropertiesListResponseV2 (unified format)
    /// - Throws: PropertiesAPIError for various error conditions
    private func handlePropertiesResponse(
        data: Data,
        request: URLRequest,
        httpResponse: HTTPURLResponse
    ) async throws
        -> PropertiesListResponseV2 {
        // Parse response as JSON to detect format
        guard let jsonObject = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw PropertiesAPIError.decodingError(
                "Response is not valid JSON",
                responseBody: String(data: data, encoding: .utf8)
            )
        }

        // Detect format based on top-level keys
        let isV2Format = jsonObject.keys.contains("data")
        let isV1Format = jsonObject.keys.contains("items")

        if isV2Format {
            // V2 format detected - decode directly
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601

            do {
                return try decoder.decode(PropertiesListResponseV2.self, from: data)
            } catch {
                let responseBody = String(data: data, encoding: .utf8)
                logRequestDetails(request)
                logResponseDetails(httpResponse, data: data)
                throw PropertiesAPIError.decodingError(
                    error.localizedDescription, responseBody: responseBody
                )
            }
        } else if isV1Format {
            // V1 format detected - decode and convert to V2
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601

            do {
                // Decode V1 format
                let v1Response = try decoder.decode(PropertiesListResponse.self, from: data)

                // Convert V1 items to V2 format
                let v2Items = v1Response.items.map { v1Item in
                    PropertyDetailsAPIResponse.fromV1(v1Item)
                }

                // Return as V2 response
                return PropertiesListResponseV2(data: v2Items)
            } catch {
                let responseBody = String(data: data, encoding: .utf8)
                logRequestDetails(request)
                logResponseDetails(httpResponse, data: data)
                throw PropertiesAPIError.decodingError(
                    "Failed to decode V1 format: \(error.localizedDescription)", responseBody: responseBody
                )
            }
        } else {
            // Unknown format
            let responseBody = String(data: data, encoding: .utf8)
            logRequestDetails(request)
            logResponseDetails(httpResponse, data: data)
            throw PropertiesAPIError.decodingError(
                "Unknown response format. Expected 'data' or 'items' key.", responseBody: responseBody
            )
        }
    }

    // MARK: - Property Details

    /// Fetch property details by ID
    /// - Parameter id: Property ID (string)
    /// - Returns: PropertyDetailsAPI containing full property details
    /// - Throws: PropertiesAPIError for various error conditions
    public func fetchPropertyDetails(id: String) async throws -> PropertyDetailsAPI {
        if appendMockData, isMockPropertyId(id) {
            return try mockPropertyDetails(id: id)
        }

        isLoading = true
        errorMessage = nil

        do {
            let supabaseURL = SupabaseConfig.shared.supabaseURL

            // UUIDs are URL-safe (only contain alphanumeric and hyphens) and should NOT be encoded
            // URL encoding UUIDs can cause backend parsing issues
            // Verify it's a valid UUID format before using directly in URL
            let isValidUUID = UUID(uuidString: id) != nil

            // Use ID directly in URL path without encoding (UUIDs are URL-safe)
            // Only encode if it's not a standard UUID format (shouldn't happen in normal flow)
            let idForURL = isValidUUID ? id : (id.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? id)

            let fullURL = "\(supabaseURL)/functions/v1/properties/\(idForURL)"

            guard let url = URL(string: fullURL) else {
                throw PropertiesAPIError.invalidURL("Invalid URL: \(fullURL)")
            }

            var request = URLRequest(url: url)
            request.httpMethod = "GET"

            // Headers prepared via EdgeFunctionsService.prepareHeaders()
            let headers = await EdgeFunctionsService.prepareHeaders(includeAuthToken: true)
            for (key, value) in headers {
                request.setValue(value, forHTTPHeaderField: key)
            }

            // Log request details (always for errors, conditionally for success)
            if Self.verboseLogging {
                logRequestDetails(request)
            }

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                // Log request details for error case
                logRequestDetails(request)
                throw PropertiesAPIError.invalidResponse("Invalid response type")
            }

            // Handle authentication errors
            if httpResponse.statusCode == 401 || httpResponse.statusCode == 403 {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Authentication required"
                let responseBody = String(data: data, encoding: .utf8)
                logRequestDetails(request)
                logResponseDetails(httpResponse, data: data)
                isLoading = false
                throw PropertiesAPIError.authenticationRequired(
                    errorMessage, statusCode: httpResponse.statusCode, responseBody: responseBody
                )
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                let responseBody = String(data: data, encoding: .utf8)
                logRequestDetails(request)
                logResponseDetails(httpResponse, data: data)
                isLoading = false
                throw PropertiesAPIError.networkError(
                    errorMessage, statusCode: httpResponse.statusCode, responseBody: responseBody
                )
            }

            // Log response details for verbose mode
            if Self.verboseLogging {
                logResponseDetails(httpResponse, data: data)
            }

            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601

            do {
                let result = try decoder.decode(PropertyDetailsAPI.self, from: data)
                if Self.verboseLogging, let jsonString = String(data: data, encoding: .utf8) {
                    let truncated = String(jsonString.prefix(500))
                    print("   Response preview: \(truncated)...")
                }
                isLoading = false
                return result
            } catch {
                let responseBody = String(data: data, encoding: .utf8)
                logRequestDetails(request)
                logResponseDetails(httpResponse, data: data)
                isLoading = false
                throw PropertiesAPIError.decodingError(
                    error.localizedDescription, responseBody: responseBody
                )
            }
        } catch let error as PropertiesAPIError {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        } catch {
            isLoading = false
            let errorMsg = "Failed to fetch property details: \(error.localizedDescription)"
            errorMessage = errorMsg
            throw PropertiesAPIError.networkError(errorMsg, statusCode: nil, responseBody: nil)
        }
    }

    // MARK: - Property Investment

    /// Fetch property investment data for a specific property
    /// - Parameter id: Property ID (string UUID)
    /// - Returns: PropertyInvestmentResponse containing investment data
    /// - Throws: PropertiesAPIError for various error conditions
    public func fetchPropertyInvestment(id: String) async throws -> PropertyInvestmentResponse {
        if appendMockData, isMockPropertyId(id) {
            return mockInvestmentResponse(id: id)
        }

        isLoading = true
        errorMessage = nil

        do {
            let supabaseURL = SupabaseConfig.shared.supabaseURL
            let fullURL = "\(supabaseURL)/functions/v1/properties/\(id)/investment"

            guard let url = URL(string: fullURL) else {
                throw PropertiesAPIError.invalidURL("Invalid URL: \(fullURL)")
            }

            var request = URLRequest(url: url)
            request.httpMethod = "GET"

            // Headers prepared via EdgeFunctionsService.prepareHeaders()
            let headers = await EdgeFunctionsService.prepareHeaders(includeAuthToken: true)
            for (key, value) in headers {
                request.setValue(value, forHTTPHeaderField: key)
            }

            // Log request details (always for errors, conditionally for success)
            if Self.verboseLogging {
                logRequestDetails(request)
            }

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                logRequestDetails(request)
                throw PropertiesAPIError.invalidResponse("Invalid response type")
            }

            // Handle authentication errors
            if httpResponse.statusCode == 401 || httpResponse.statusCode == 403 {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Authentication required"
                let responseBody = String(data: data, encoding: .utf8)
                logRequestDetails(request)
                logResponseDetails(httpResponse, data: data)
                isLoading = false
                throw PropertiesAPIError.authenticationRequired(
                    errorMessage, statusCode: httpResponse.statusCode, responseBody: responseBody
                )
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                let responseBody = String(data: data, encoding: .utf8)
                logRequestDetails(request)
                logResponseDetails(httpResponse, data: data)
                isLoading = false
                throw PropertiesAPIError.networkError(
                    errorMessage, statusCode: httpResponse.statusCode, responseBody: responseBody
                )
            }

            // Log response details for verbose mode
            if Self.verboseLogging {
                logResponseDetails(httpResponse, data: data)
            }

            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601

            do {
                let result = try decoder.decode(PropertyInvestmentResponse.self, from: data)
                if Self.verboseLogging, let jsonString = String(data: data, encoding: .utf8) {
                    let truncated = String(jsonString.prefix(500))
                    print("Response preview: \(truncated)...")
                }
                isLoading = false
                return result
            } catch {
                let responseBody = String(data: data, encoding: .utf8)
                logRequestDetails(request)
                logResponseDetails(httpResponse, data: data)
                isLoading = false
                throw PropertiesAPIError.decodingError(
                    error.localizedDescription, responseBody: responseBody
                )
            }
        } catch let error as PropertiesAPIError {
            isLoading = false
            errorMessage = error.localizedDescription
            throw error
        } catch {
            isLoading = false
            let errorMsg = "Failed to fetch property investment: \(error.localizedDescription)"
            errorMessage = errorMsg
            throw PropertiesAPIError.networkError(errorMsg, statusCode: nil, responseBody: nil)
        }
    }

    // MARK: - Mock Data

    /// Returns a list of 4 mock properties, one per scenario
    /// All use status "available" so they appear in the default tab;
    /// the real scenario status is applied in fetchPropertyDetails
    private func mockPropertiesList() -> PropertiesListResponseV2 {
        // Spread `expFiveYearReturn` across the four mock scenarios so the
        // home-screen strategy filter (`.capitalAppreciation` / `.balanced`
        // / `.highYield`) returns non-empty results for every option.
        let expFiveYearReturnByIndex: [Double] = [0.60, 0.40, 0.40, 0.20]
        let items = mockPropertyScenarios.enumerated().map { index, entry in
            let scenario = entry.scenario
            // Funded scenarios surface on the "Funded" status tab; the rest
            // stay on "Available" alongside Edge + backend-core data.
            let mockStatus = scenario.isFundedClosed ? "funded_closed" : "available"
            let fundedFraction: Double = scenario.isFundedClosed ? 1.0 : 0.65

            return PropertyDetailsAPIResponse(
                id: entry.id,
                title: "[\(scenario.label)] Mock Property \(index + 1), Dubai",
                description: "Mock property for scenario: \(scenario.label)",
                status: mockStatus,
                objectStatus: "rented",
                bedrooms: index,
                bathrooms: 1,
                area: 800 + Double(index) * 200,
                landmark: LandmarkInfo(name: "Burj Khalifa", distance: 1.45),
                price: 400_000 + Double(index) * 100_000,
                expFiveYearReturn: expFiveYearReturnByIndex[index],
                funded: fundedFraction,
                coordinates: [
                    [55.2744, 25.1972],
                    [55.2754, 25.1972],
                    [55.2754, 25.1982],
                    [55.2744, 25.1982],
                    [55.2744, 25.1972],
                ],
                viewed: false,
                images: nil,
                propertyCost: nil,
                date: nil,
                propertySalesPrice: nil,
                salesDate: nil,
                rentPaid: nil,
                totalReturn: nil,
                investors: 250
            )
        }
        return PropertiesListResponseV2(data: items)
    }

    /// Returns mock PropertyDetailsAPI for a specific property, keyed by ID
    private func mockPropertyDetails(id: String) throws -> PropertyDetailsAPI {
        let scenario = scenarioForProperty(id: id)
        let status = scenario.isFundedClosed ? "funded_closed" : "active"
        let fundedAmount = scenario.isFundedClosed ? 500_000 : 325_000
        let totalAmount = 500_000
        let investors = scenario.isFundedClosed ? 420 : 250

        let json = """
        {
            "id": "\(id)",
            "title": "[\(scenario.label)] Mock Property, Dubai",
            "status": "\(status)",
            "bedrooms": 0,
            "sizeSqFt": 1002,
            "descriptions": {
                "short": "Mock property for scenario: \(scenario.label)",
                "long": "Mock property for testing. Scenario: \(scenario.label)."
            },
            "badges": {},
            "media": {"images": []},
            "location": {"city": "Dubai", "landmark": "Burj Khalifa", "distanceToLandmarkKm": 1.45},
            "funding": {
                "fundedAmount": \(fundedAmount),
                "totalAmount": \(totalAmount),
                "investors": \(investors),
                "averageInvestment": 14900,
                "netRentalReturn": 7.32,
                "valueGrowth": 9.86,
                "fiveYearReturn": 42.6,
                "timeline": {
                    "status": "\(scenario.isFundedClosed ? "funded-closed" : "funding-timeline")",
                    "events": [
                        {"label": "Establishing an SPV", "date": "2025-04-15", "status": "completed"},
                        {"label": "Fund Transfer", "date": "2025-04-15", "status": "completed"},
                        {"label": "Title Deed Transfer", "date": "2025-04-15", "status": "in_progress"},
                        {"label": "First Rental Payment", "date": "2025-06-30", "status": "pending"},
                        {"label": "Second Rental Payment", "date": "2025-09-30", "status": "pending"}
                    ]
                }
            },
            "financials": {
                "annualRentalReturn": 7.32,
                "annualValueGrowth": 9.86,
                "est5YearReturn": 42.6
            },
            "yield": {"currentValuation": 400000},
            "popularity": {"peopleViewedLifetime": 69420},
            "documentsGrouped": []
        }
        """

        guard let data = json.data(using: .utf8) else {
            throw PropertiesAPIError.decodingError("Failed to create mock JSON data", responseBody: nil)
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(PropertyDetailsAPI.self, from: data)
    }

    /// Returns mock PropertyInvestmentResponse keyed by property ID
    private func mockInvestmentResponse(id: String) -> PropertyInvestmentResponse {
        let scenario = scenarioForProperty(id: id)

        if scenario.hasInvestments {
            return PropertyInvestmentResponse(
                hasInvestments: true,
                userInvestmentAmount: 5000,
                totalRentEarned: 55000,
                totalValueGrowth: 100_000,
                rentEarnedTotal: 55000,
                netRentalReturn: 7.32,
                yourShare: YourShareData(
                    rentEarned: 5000,
                    valueGrowth: 15123,
                    netRentalReturn: 7.32
                )
            )
        }

        return PropertyInvestmentResponse(
            hasInvestments: false,
            userInvestmentAmount: nil,
            totalRentEarned: 55000,
            totalValueGrowth: 100_000,
            rentEarnedTotal: nil,
            netRentalReturn: 7.32,
            yourShare: nil
        )
    }

    // MARK: - Debug Logging Helpers

    /// Log request details including method, URL, headers, and body
    private func logRequestDetails(_ request: URLRequest) {
        print("📤 REQUEST:")
        print("   Method: \(request.httpMethod ?? "N/A")")
        print("   URL: \(request.url?.absoluteString ?? "N/A")")
        print("   Headers:")
        request.allHTTPHeaderFields?.forEach { key, value in
            let maskedValue = key == "Authorization" ? "Bearer ***" : value
            print("     \(key): \(maskedValue)")
        }
        if let body = request.httpBody {
            if let bodyString = String(data: body, encoding: .utf8) {
                print("   Body: \(bodyString)")
            } else {
                print("   Body: [Binary data, \(body.count) bytes]")
            }
        }
    }

    /// Log response details including status, headers, and body
    private func logResponseDetails(_ response: HTTPURLResponse, data: Data?) {
        print("📥 RESPONSE:")
        print("   Status: \(response.statusCode)")
        print("   Headers:")
        for (key, value) in response.allHeaderFields {
            print("     \(key): \(value)")
        }
        if let data {
            print("   Body Size: \(data.count) bytes")
            if let bodyString = String(data: data, encoding: .utf8) {
                let truncated =
                    bodyString.count > 10000
                        ? String(bodyString.prefix(10000)) + "... [truncated]"
                        : bodyString
                print("   Body: \(truncated)")
            } else {
                print("   Body: [Binary data, cannot decode as UTF-8]")
            }
        } else {
            print("   Body: [No data]")
        }
    }
}

// MARK: - Properties API Error

public enum PropertiesAPIError: Error, LocalizedError {
    case authenticationRequired(String, statusCode: Int?, responseBody: String?)
    case networkError(String, statusCode: Int?, responseBody: String?)
    case invalidResponse(String)
    case invalidURL(String)
    case decodingError(String, responseBody: String?)

    public var errorDescription: String? {
        switch self {
        case let .authenticationRequired(message, statusCode, responseBody):
            var desc = "Authentication Required: \(message)"
            if let statusCode {
                desc += " (HTTP \(statusCode))"
            }
            if let responseBody, !responseBody.isEmpty {
                let snippet = String(responseBody.prefix(200))
                desc += "\nResponse: \(snippet)"
            }
            return desc
        case let .networkError(message, statusCode, responseBody):
            var desc = "Network Error: \(message)"
            if let statusCode {
                desc += " (HTTP \(statusCode))"
            }
            if let responseBody, !responseBody.isEmpty {
                let snippet = String(responseBody.prefix(200))
                desc += "\nResponse: \(snippet)"
            }
            return desc
        case let .invalidResponse(message):
            return "Invalid Response: \(message)"
        case let .invalidURL(message):
            return "Invalid URL: \(message)"
        case let .decodingError(message, responseBody):
            var desc = "Decoding Error: \(message)"
            if let responseBody, !responseBody.isEmpty {
                let snippet = String(responseBody.prefix(200))
                desc += "\nResponse: \(snippet)"
            }
            return desc
        }
    }

    public var localizedDescription: String {
        errorDescription ?? "Unknown error"
    }
}
