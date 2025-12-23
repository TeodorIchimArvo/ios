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
                    errorMessage, statusCode: httpResponse.statusCode, responseBody: responseBody)
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                let responseBody = String(data: data, encoding: .utf8)
                logRequestDetails(request)
                logResponseDetails(httpResponse, data: data)
                isLoading = false
                throw PropertiesAPIError.networkError(
                    errorMessage, statusCode: httpResponse.statusCode, responseBody: responseBody)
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
                    error.localizedDescription, responseBody: responseBody)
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
                    errorMessage, statusCode: httpResponse.statusCode, responseBody: responseBody)
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                let responseBody = String(data: data, encoding: .utf8)
                logRequestDetails(request)
                logResponseDetails(httpResponse, data: data)
                isLoading = false
                throw PropertiesAPIError.networkError(
                    errorMessage, statusCode: httpResponse.statusCode, responseBody: responseBody)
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
            let result = try await handlePropertiesResponse(data: data, request: request, httpResponse: httpResponse)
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
    ) async throws -> PropertiesListResponseV2 {
        // Parse response as JSON to detect format
        guard let jsonObject = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw PropertiesAPIError.decodingError("Response is not valid JSON", responseBody: String(data: data, encoding: .utf8))
        }
        
        // Detect format based on top-level keys
        let isV2Format = jsonObject.keys.contains("data")
        let isV1Format = jsonObject.keys.contains("items")
        
        if isV2Format {
            // V2 format detected - decode directly
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            
            do {
                let result = try decoder.decode(PropertiesListResponseV2.self, from: data)
                return result
            } catch {
                let responseBody = String(data: data, encoding: .utf8)
                logRequestDetails(request)
                logResponseDetails(httpResponse, data: data)
                throw PropertiesAPIError.decodingError(
                    error.localizedDescription, responseBody: responseBody)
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
                    "Failed to decode V1 format: \(error.localizedDescription)", responseBody: responseBody)
            }
            
        } else {
            // Unknown format
            let responseBody = String(data: data, encoding: .utf8)
            logRequestDetails(request)
            logResponseDetails(httpResponse, data: data)
            throw PropertiesAPIError.decodingError(
                "Unknown response format. Expected 'data' or 'items' key.", responseBody: responseBody)
        }
    }

    // MARK: - Property Details

    /// Fetch property details by ID
    /// - Parameter id: Property ID (string)
    /// - Returns: PropertyDetailsAPI containing full property details
    /// - Throws: PropertiesAPIError for various error conditions
    public func fetchPropertyDetails(id: String) async throws -> PropertyDetailsAPI {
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
                    errorMessage, statusCode: httpResponse.statusCode, responseBody: responseBody)
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                let responseBody = String(data: data, encoding: .utf8)
                logRequestDetails(request)
                logResponseDetails(httpResponse, data: data)
                isLoading = false
                throw PropertiesAPIError.networkError(
                    errorMessage, statusCode: httpResponse.statusCode, responseBody: responseBody)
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
                    error.localizedDescription, responseBody: responseBody)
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
                    errorMessage, statusCode: httpResponse.statusCode, responseBody: responseBody)
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                let responseBody = String(data: data, encoding: .utf8)
                logRequestDetails(request)
                logResponseDetails(httpResponse, data: data)
                isLoading = false
                throw PropertiesAPIError.networkError(
                    errorMessage, statusCode: httpResponse.statusCode, responseBody: responseBody)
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
                    error.localizedDescription, responseBody: responseBody)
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
        response.allHeaderFields.forEach { key, value in
            print("     \(key): \(value)")
        }
        if let data = data {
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
        case .authenticationRequired(let message, let statusCode, let responseBody):
            var desc = "Authentication Required: \(message)"
            if let statusCode = statusCode {
                desc += " (HTTP \(statusCode))"
            }
            if let responseBody = responseBody, !responseBody.isEmpty {
                let snippet = String(responseBody.prefix(200))
                desc += "\nResponse: \(snippet)"
            }
            return desc
        case .networkError(let message, let statusCode, let responseBody):
            var desc = "Network Error: \(message)"
            if let statusCode = statusCode {
                desc += " (HTTP \(statusCode))"
            }
            if let responseBody = responseBody, !responseBody.isEmpty {
                let snippet = String(responseBody.prefix(200))
                desc += "\nResponse: \(snippet)"
            }
            return desc
        case .invalidResponse(let message):
            return "Invalid Response: \(message)"
        case .invalidURL(let message):
            return "Invalid URL: \(message)"
        case .decodingError(let message, let responseBody):
            var desc = "Decoding Error: \(message)"
            if let responseBody = responseBody, !responseBody.isEmpty {
                let snippet = String(responseBody.prefix(200))
                desc += "\nResponse: \(snippet)"
            }
            return desc
        }
    }

    public var localizedDescription: String {
        return errorDescription ?? "Unknown error"
    }
}
