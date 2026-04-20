//
//  EdgeFunctionsService.swift
//  Networking
//
//  Created by Konrad on 15.01.2025.
//

import Foundation
import Supabase
import Functions

/// Service for calling Supabase Edge Functions
@MainActor
public class EdgeFunctionsService: ObservableObject {
    public static let shared = EdgeFunctionsService()
    
    private let supabaseManager = SupabaseClientManager.shared
    private let functions: FunctionsClient
    
    @Published public var isLoading: Bool = false
    @Published public var errorMessage: String?
    
    private init() {
        self.functions = supabaseManager.functions
    }
    
    // MARK: - Shared Header Preparation
    
    /// Prepare HTTP headers for Supabase API requests
    /// - Parameter includeAuthToken: If true, upgrades Authorization header to session token when available
    /// - Returns: Dictionary of HTTP headers including Authorization, apikey, and Content-Type
    public static func prepareHeaders(includeAuthToken: Bool = true) async -> [String: String] {
        let anonKey = SupabaseConfig.shared.supabaseAnonKey
        var headers: [String: String] = [
            "Authorization": "Bearer \(anonKey)",
            "apikey": "apikey \(anonKey)",
            "Content-Type": "application/json"
        ]
        
        if includeAuthToken, let session = try? await SupabaseClientManager.shared.auth.session {
            headers["Authorization"] = "Bearer \(session.accessToken)"
        }
        
        return headers
    }
    
    // MARK: - Generic Edge Function Call (using direct HTTP)
    
    /// Call an edge function with a request body using direct HTTP
    /// - Parameters:
    ///   - functionName: Name of the edge function to call
    ///   - body: Request body (will be encoded as JSON)
    /// - Returns: Decoded response of type T
    private func invokeFunction<T: Decodable>(
        functionName: String,
        body: [String: Any]? = nil
    ) async throws -> T {
        isLoading = true
        errorMessage = nil
        
        do {
            print("📞 EdgeFunctionsService - Calling function: \(functionName)")
            
            let supabaseURL = SupabaseConfig.shared.supabaseURL
            let fullURL = "\(supabaseURL)/functions/v1/\(functionName)"
            
            guard let url = URL(string: fullURL) else {
                throw EdgeFunctionError.invalidResponse("Invalid URL: \(fullURL)")
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            
            // Headers prepared via shared prepareHeaders method
            let headers = await Self.prepareHeaders(includeAuthToken: true)
            for (key, value) in headers {
                request.setValue(value, forHTTPHeaderField: key)
            }
            
            if let body = body {
                let jsonData = try JSONSerialization.data(withJSONObject: body)
                request.httpBody = jsonData
                print("   - Request body: \(String(data: jsonData, encoding: .utf8) ?? "nil")")
            }
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw EdgeFunctionError.networkError("Invalid response type")
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                print("❌ EdgeFunctionsService - HTTP \(httpResponse.statusCode): \(errorMessage)")
                throw EdgeFunctionError.networkError("HTTP \(httpResponse.statusCode): \(errorMessage)")
            }
            
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            
            // Try direct decoding first (for responses that already have 'ok' field like SignUpValidationResponse)
            do {
                let result = try decoder.decode(T.self, from: data)
                print("✅ EdgeFunctionsService - Function \(functionName) succeeded")
                isLoading = false
                return result
            } catch {
                // If direct decoding fails, try Supabase function response format
                if let functionResponse = try? decoder.decode(SupabaseFunctionResponse<T>.self, from: data) {
                    if functionResponse.ok, let responseData = functionResponse.data {
                        print("✅ EdgeFunctionsService - Function \(functionName) succeeded")
                        isLoading = false
                        return responseData
                    } else {
                        throw EdgeFunctionError.invalidResponse("Function returned ok: false")
                    }
                } else {
                    // Re-throw the original decoding error
                    throw error
                }
            }
            
        } catch {
            isLoading = false
            let errorMsg = "Failed to call function \(functionName): \(error.localizedDescription)"
            errorMessage = errorMsg
            print("❌ EdgeFunctionsService - \(errorMsg)")
            throw error
        }
    }
    
    // MARK: - Sign Up Validation
    
    /// Validate sign-up data before creating account
    public func validateSignUp(_ data: SignUpValidationRequest) async throws -> SignUpValidationResponse {
        let body: [String: Any] = [
            "email": data.email,
            "password": data.password,
            "first_name": data.firstName,
            "last_name": data.lastName,
            "phone_prefix": data.phonePrefix,
            "phone_number": data.phoneNumber,
            "residency": data.residency,
            "country": data.country,
            "birthdate": data.birthdate
        ]
        
        return try await invokeFunction(
            functionName: "sign-up-validate",
            body: body
        )
    }
    
    // MARK: - KYC/Verification Functions
    
    /// Get investment amount (first step)
    public func getKYCFirstStep() async throws -> KYCFirstStepResponse {
        return try await invoke(
            functionName: "kyc",
            path: "/first-step",
            method: "GET"
        )
    }
    
    /// Get investment range (min/max)
    public func getKYCInvestRange() async throws -> KYCInvestRangeResponse {
        return try await invoke(
            functionName: "kyc",
            path: "/first-step/invest-range",
            method: "GET"
        )
    }
    
    /// Set investment amount (first step)
    public func setKYCFirstStep(_ amount: Double) async throws -> EmptyResponse {
        let body: [String: Any] = [
            "invest_per_month": amount
        ]
        
        return try await invoke(
            functionName: "kyc",
            path: "/first-step",
            method: "PUT",
            body: body
        )
    }
    
    /// Get employment status (second step)
    public func getKYCSecondStep() async throws -> KYCSecondStepResponse {
        return try await invoke(
            functionName: "kyc",
            path: "/second-step",
            method: "GET"
        )
    }
    
    /// Set employment status (second step)
    public func setKYCSecondStep(_ employmentStatusId: String) async throws -> EmptyResponse {
        let body: [String: Any] = [
            "employment_status_id": employmentStatusId
        ]
        
        return try await invoke(
            functionName: "kyc",
            path: "/second-step",
            method: "PUT",
            body: body
        )
    }
    
    /// Get job title and employment industry (third step)
    public func getKYCThirdStep() async throws -> KYCThirdStepResponse {
        return try await invoke(
            functionName: "kyc",
            path: "/third-step",
            method: "GET"
        )
    }
    
    /// Set job title and employment industry (third step)
    public func setKYCThirdStep(employmentIndustryId: String, jobTitleId: String) async throws -> EmptyResponse {
        let body: [String: Any] = [
            "employment_industry_id": employmentIndustryId,
            "job_title_id": jobTitleId
        ]
        
        return try await invoke(
            functionName: "kyc",
            path: "/third-step",
            method: "PUT",
            body: body
        )
    }
    
    /// Get employer details (fourth step)
    public func getKYCFourthStep() async throws -> KYCFourthStepResponse {
        return try await invoke(
            functionName: "kyc",
            path: "/fourth-step",
            method: "GET"
        )
    }
    
    /// Set employer details (fourth step)
    public func setKYCFourthStep(name: String, countryOfEmploymentId: String, fullAddress: String) async throws -> EmptyResponse {
        let body: [String: Any] = [
            "name": name,
            "country_of_employment_id": countryOfEmploymentId,
            "full_address": fullAddress
        ]
        
        return try await invoke(
            functionName: "kyc",
            path: "/fourth-step",
            method: "PUT",
            body: body
        )
    }
    
    /// Get employer address details (fifth step)
    public func getKYCFifthStep() async throws -> KYCFifthStepResponse {
        return try await invoke(
            functionName: "kyc",
            path: "/fifth-step",
            method: "GET"
        )
    }
    
    /// Set employer address details (fifth step)
    public func setKYCFifthStep(street: String, apartment: String, city: String, postalCode: String, countryOfEmploymentId: String) async throws -> EmptyResponse {
        let body: [String: Any] = [
            "street": street,
            "apartment": apartment,
            "city": city,
            "postal_code": postalCode,
            "country_of_employment_id": countryOfEmploymentId
        ]
        
        return try await invoke(
            functionName: "kyc",
            path: "/fifth-step",
            method: "PUT",
            body: body
        )
    }
    
    /// Get wealth source (sixth step)
    public func getKYCSixthStep() async throws -> KYCSixthStepResponse {
        return try await invoke(
            functionName: "kyc",
            path: "/sixth-step",
            method: "GET"
        )
    }
    
    /// Set wealth source (sixth step)
    public func setKYCSixthStep(_ wealthSourceId: String) async throws -> EmptyResponse {
        let body: [String: Any] = [
            "wealth_source_id": wealthSourceId
        ]
        
        return try await invoke(
            functionName: "kyc",
            path: "/sixth-step",
            method: "PUT",
            body: body
        )
    }
    
    // MARK: - KYC (new backend at arvo-backend-core-dev.fly.dev)

    /// Submit KYC pre-screening data — creates an Applicant on the backend.
    /// Must be called before `createKycSession()`.
    public func kycPreScreening(_ body: KYCPreScreeningRequest) async throws -> KYCStatusResponse {
        let dict: [String: Any?] = [
            "primaryCitizenship": body.primaryCitizenship,
            "dualCitizenship": body.dualCitizenship as Any?,
            "employmentStatus": body.employmentStatus,
            "employerName": body.employerName,
            "employerAddress": body.employerAddress,
            "fundsSources": body.fundsSources,
            "fundsSourceDetails": body.fundsSourceDetails
        ]
        return try await invokeBackendCore(
            path: "/kyc/pre-screening",
            method: "POST",
            body: dict.compactMapValues { $0 }
        )
    }

    /// Create an Ondato verification session for the current user.
    /// Returns `{sessionId, redirectUrl}` — pass `sessionId` to `Ondato.sdk.setIdentityVerificationId(_:)`.
    public func createKycSession() async throws -> KYCSessionResponse {
        return try await invokeBackendCore(
            path: "/kyc/session",
            method: "POST"
        )
    }

    /// Poll the user's KYC status. Call after Ondato completes.
    public func getKycStatus() async throws -> KYCStatusResponse {
        return try await invokeBackendCore(
            path: "/kyc/status",
            method: "GET"
        )
    }

    /// Fetch the list of countries the platform cannot service.
    public func getKycBlockedCountries() async throws -> [KYCBlockedCountry] {
        return try await invokeBackendCore(
            path: "/kyc/blocked-countries",
            method: "GET"
        )
    }

    /// Fetch the full country list for nationality/residency pickers.
    /// Mirrors backend `GET /countries` → `CountryResponse{countryCode, countryName}`.
    public func getCountries() async throws -> [CountryListItem] {
        return try await invokeBackendCore(
            path: "/countries",
            method: "GET"
        )
    }

    // MARK: - User Preferences (new backend)

    /// Fetch the current user's preferences (display currency, etc.).
    public func getUserPreferences() async throws -> UserPreferenceResponse {
        return try await invokeBackendCore(
            path: "/user/preferences",
            method: "GET"
        )
    }

    /// Update the current user's preferences (currently just `displayCurrency`).
    public func updateUserPreferences(displayCurrency: String) async throws -> UserPreferenceResponse {
        return try await invokeBackendCore(
            path: "/user/preferences",
            method: "PUT",
            body: ["displayCurrency": displayCurrency]
        )
    }


    /// Final verification check
    public func verifyKYC() async throws -> EmptyResponse {
        return try await invoke(
            functionName: "kyc",
            path: "/verify",
            method: "PUT",
            body: nil
        )
    }
    
    /// Check if profile initialization data is complete
    public func checkProfileInitData() async throws -> ProfileCheckResponse {
        return try await invoke(
            functionName: "kyc",
            path: "/profile/check",
            method: "GET"
        )
    }
    
    /// Update profile data
    public func updateProfile(_ request: UpdateProfileRequest) async throws -> EmptyResponse {
        let body: [String: Any] = [
            "first_name": request.firstName,
            "last_name": request.lastName,
            "phone_prefix": request.phonePrefix,
            "phone_number": request.phoneNumber,
            "residency_id": request.residencyId,
            "citizenship_id": request.citizenshipId,
            "birthdate": request.birthdate
        ]
        
        return try await invoke(
            functionName: "kyc",
            path: "/profile",
            method: "PUT",
            body: body
        )
    }
    
    // MARK: - Dictionaries
    
    /// Get dictionary values
    public func getDictionaryValues(
        code: String? = nil,
        name: String? = nil,
        numberCode: Int? = nil,
        dictionaryValueId: String? = nil,
        dependencyId: String? = nil
    ) async throws -> [KYCDictionaryValue] {
        var queryParams: [String: String] = [:]
        if let code = code { queryParams["code"] = code }
        if let name = name { queryParams["name"] = name }
        if let numberCode = numberCode { queryParams["number_code"] = "\(numberCode)" }
        if let dictionaryValueId = dictionaryValueId { queryParams["dictionary_value_id"] = dictionaryValueId }
        if let dependencyId = dependencyId { queryParams["dependency_id"] = dependencyId }
        
        return try await invoke(
            functionName: "dictionaries",
            path: "/values",
            method: "GET",
            queryParams: queryParams
        )
    }
    
    // MARK: - Helper Method with Path Support
    
    /// Call an edge function with a specific path and method
    /// Uses direct HTTP requests to support Hono routing within functions
    private func invoke<T: Decodable>(
        functionName: String,
        path: String,
        method: String = "GET",
        body: [String: Any]? = nil,
        queryParams: [String: String]? = nil
    ) async throws -> T {
        isLoading = true
        errorMessage = nil
        
        do {
            print("📞 EdgeFunctionsService - Calling function: \(functionName)\(path) [\(method)]")
            
            // Build query string if provided
            var queryString = ""
            if let queryParams = queryParams, !queryParams.isEmpty {
                let queryParts = queryParams.map { "\($0.key)=\($0.value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? $0.value)" }
                queryString = "?" + queryParts.joined(separator: "&")
            }
            
            // Construct full URL for Supabase Edge Function
            let supabaseURL = SupabaseConfig.shared.supabaseURL
            let fullURL = "\(supabaseURL)/functions/v1/\(functionName)\(path)\(queryString)"
            
            guard let url = URL(string: fullURL) else {
                throw EdgeFunctionError.invalidResponse("Invalid URL: \(fullURL)")
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = method
            
            // Headers prepared via shared prepareHeaders method
            let headers = await Self.prepareHeaders(includeAuthToken: true)
            for (key, value) in headers {
                request.setValue(value, forHTTPHeaderField: key)
            }
            
            if let body = body, (method == "POST" || method == "PUT") {
                let jsonData = try JSONSerialization.data(withJSONObject: body)
                request.httpBody = jsonData
                print("   - Request body: \(String(data: jsonData, encoding: .utf8) ?? "nil")")
            }
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw EdgeFunctionError.networkError("Invalid response type")
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                print("❌ EdgeFunctionsService - HTTP \(httpResponse.statusCode): \(errorMessage)")
                throw EdgeFunctionError.networkError("HTTP \(httpResponse.statusCode): \(errorMessage)")
            }
            
            // Parse response - Supabase Functions with Hono return { ok: true, data: {...} } format
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            
            // Try direct decoding first (for responses that already have 'ok' field)
            do {
                let result = try decoder.decode(T.self, from: data)
                print("✅ EdgeFunctionsService - Function \(functionName)\(path) succeeded")
                isLoading = false
                return result
            } catch {
                // If direct decoding fails, try Supabase function response format
                if let functionResponse = try? decoder.decode(SupabaseFunctionResponse<T>.self, from: data) {
                    if functionResponse.ok, let responseData = functionResponse.data {
                        print("✅ EdgeFunctionsService - Function \(functionName)\(path) succeeded")
                        isLoading = false
                        return responseData
                    } else {
                        throw EdgeFunctionError.invalidResponse("Function returned ok: false")
                    }
                } else {
                    // Re-throw the original decoding error
                    throw error
                }
            }
            
        } catch {
            isLoading = false
            let errorMsg = "Failed to call function \(functionName)\(path): \(error.localizedDescription)"
            errorMessage = errorMsg
            print("❌ EdgeFunctionsService - \(errorMsg)")
            throw error
        }
    }

    // MARK: - Backend Core (Fly.dev) generic invoke

    /// Generic call to the Arvo backend core API (Fly.dev), distinct from Supabase edge functions.
    /// Auth is the user's Supabase access token. JSON request/response.
    private func invokeBackendCore<T: Decodable>(
        path: String,
        method: String = "GET",
        body: [String: Any]? = nil
    ) async throws -> T {
        isLoading = true
        errorMessage = nil

        do {
            let baseURL = SupabaseConfig.shared.backendCoreURL
            guard !baseURL.isEmpty else {
                throw EdgeFunctionError.invalidResponse("Backend core URL is not configured for this environment")
            }
            let fullURL = "\(baseURL)\(path)"
            print("📞 EdgeFunctionsService - Calling backend core: \(method) \(fullURL)")

            guard let url = URL(string: fullURL) else {
                throw EdgeFunctionError.invalidResponse("Invalid URL: \(fullURL)")
            }

            var request = URLRequest(url: url)
            request.httpMethod = method
            request.timeoutInterval = 30
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.setValue("application/json", forHTTPHeaderField: "Accept")

            // Use the user's Supabase access token for auth (no apikey header — that's Supabase-only)
            if let session = try? await SupabaseClientManager.shared.auth.session {
                request.setValue("Bearer \(session.accessToken)", forHTTPHeaderField: "Authorization")
            }

            if let body = body, (method == "POST" || method == "PUT" || method == "PATCH") {
                let jsonData = try JSONSerialization.data(withJSONObject: body)
                request.httpBody = jsonData
                print("   - Request body: \(String(data: jsonData, encoding: .utf8) ?? "nil")")
            }

            let (data, response) = try await URLSession.shared.data(for: request)

            let rawBody = String(data: data, encoding: .utf8) ?? "<non-utf8>"
            print("   - Response [\(method) \(path)]: \(rawBody.prefix(500))")

            guard let httpResponse = response as? HTTPURLResponse else {
                throw EdgeFunctionError.networkError("Invalid response type")
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                print("❌ EdgeFunctionsService - HTTP \(httpResponse.statusCode): \(rawBody)")
                throw EdgeFunctionError.httpError(statusCode: httpResponse.statusCode, body: rawBody)
            }

            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601

            let result: T
            do {
                result = try decoder.decode(T.self, from: data)
            } catch {
                print("❌ EdgeFunctionsService - Decode failed for \(T.self): \(error)")
                print("   - Raw body was: \(rawBody.prefix(1000))")
                throw error
            }
            print("✅ EdgeFunctionsService - Backend core \(method) \(path) succeeded")
            isLoading = false
            return result
        } catch {
            isLoading = false
            let errorMsg = "Failed to call backend core \(method) \(path): \(error.localizedDescription)"
            errorMessage = errorMsg
            print("❌ EdgeFunctionsService - \(errorMsg)")
            throw error
        }
    }
}

// MARK: - Request/Response Models

public struct OnboardingDataRequest: Codable {
    public let firstName: String
    public let lastName: String
    public let email: String
    public let phoneNumber: String?
    public let dateOfBirth: String?
    public let citizenship: String?
    public let residency: String?
    public let employmentStatus: String?
    public let employerName: String?
    public let countryOfEmployment: String?
    public let employerAddress: String?
    public let employmentIndustry: String?
    public let jobTitle: String?
    public let wealthSource: String?
    public let monthlyInvestmentAmount: String?
    public let residentialSituation: String?
    public let termsAccepted: Bool
    
    public init(
        firstName: String,
        lastName: String,
        email: String,
        phoneNumber: String? = nil,
        dateOfBirth: String? = nil,
        citizenship: String? = nil,
        residency: String? = nil,
        employmentStatus: String? = nil,
        employerName: String? = nil,
        countryOfEmployment: String? = nil,
        employerAddress: String? = nil,
        employmentIndustry: String? = nil,
        jobTitle: String? = nil,
        wealthSource: String? = nil,
        monthlyInvestmentAmount: String? = nil,
        residentialSituation: String? = nil,
        termsAccepted: Bool = false
    ) {
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
        self.phoneNumber = phoneNumber
        self.dateOfBirth = dateOfBirth
        self.citizenship = citizenship
        self.residency = residency
        self.employmentStatus = employmentStatus
        self.employerName = employerName
        self.countryOfEmployment = countryOfEmployment
        self.employerAddress = employerAddress
        self.employmentIndustry = employmentIndustry
        self.jobTitle = jobTitle
        self.wealthSource = wealthSource
        self.monthlyInvestmentAmount = monthlyInvestmentAmount
        self.residentialSituation = residentialSituation
        self.termsAccepted = termsAccepted
    }
}

public struct OnboardingDataResponse: Codable {
    public let success: Bool
    public let message: String?
    public let profileId: String?
    
    public init(success: Bool, message: String? = nil, profileId: String? = nil) {
        self.success = success
        self.message = message
        self.profileId = profileId
    }
}

public struct VerificationDocumentsRequest: Codable {
    public let documentType: String
    public let documentData: String // Base64 encoded document or document URL
    public let residentialSituation: String?
    
    public init(documentType: String, documentData: String, residentialSituation: String? = nil) {
        self.documentType = documentType
        self.documentData = documentData
        self.residentialSituation = residentialSituation
    }
}

public struct VerificationDocumentsResponse: Codable {
    public let success: Bool
    public let message: String?
    public let verificationId: String?
    public let status: String?
    
    public init(success: Bool, message: String? = nil, verificationId: String? = nil, status: String? = nil) {
        self.success = success
        self.message = message
        self.verificationId = verificationId
        self.status = status
    }
}

public struct VerificationStatusResponse: Codable {
    public let status: String
    public let isVerified: Bool
    public let message: String?
    public let pendingDocuments: [String]?
    
    public init(status: String, isVerified: Bool, message: String? = nil, pendingDocuments: [String]? = nil) {
        self.status = status
        self.isVerified = isVerified
        self.message = message
        self.pendingDocuments = pendingDocuments
    }
}

public struct VerificationStartResponse: Codable {
    public let success: Bool
    public let message: String?
    public let verificationId: String?
    
    public init(success: Bool, message: String? = nil, verificationId: String? = nil) {
        self.success = success
        self.message = message
        self.verificationId = verificationId
    }
}

// MARK: - Sign Up Validation Models

public struct SignUpValidationRequest: Codable {
    public let email: String
    public let password: String
    public let firstName: String
    public let lastName: String
    public let phonePrefix: String
    public let phoneNumber: String
    public let residency: String
    public let country: String
    public let birthdate: String // YYYY-MM-DD format
    
    public init(
        email: String,
        password: String,
        firstName: String,
        lastName: String,
        phonePrefix: String,
        phoneNumber: String,
        residency: String,
        country: String,
        birthdate: String
    ) {
        self.email = email
        self.password = password
        self.firstName = firstName
        self.lastName = lastName
        self.phonePrefix = phonePrefix
        self.phoneNumber = phoneNumber
        self.residency = residency
        self.country = country
        self.birthdate = birthdate
    }
}

public struct SignUpValidationResponse: Codable {
    public let ok: Bool
    public let userPreview: UserPreview?
    public let issues: [ValidationIssue]?
    
    enum CodingKeys: String, CodingKey {
        case ok
        case userPreview = "user_preview"
        case issues
    }
    
    public struct UserPreview: Codable {
        public let name: String
        public let email: String
    }
    
    public struct ValidationIssue: Codable {
        public let path: String
        public let message: String
        public let code: String
    }
}

// MARK: - KYC Response Models

public struct KYCFirstStepResponse: Codable {
    public let investPerMonth: Double?
    
    enum CodingKeys: String, CodingKey {
        case investPerMonth = "invest_per_month"
    }
}

public struct KYCInvestRangeResponse: Codable {
    public let minInvestment: Double
    public let maxInvestment: Double
    
    enum CodingKeys: String, CodingKey {
        case minInvestment = "min_investment"
        case maxInvestment = "max_investment"
    }
}

public struct KYCSecondStepResponse: Codable {
    public let employmentStatusId: String?
    public let employmentStatusValue: String?
    
    enum CodingKeys: String, CodingKey {
        case employmentStatusId = "employment_status_id"
        case employmentStatusValue = "employment_status_value"
    }
}

public struct KYCThirdStepResponse: Codable {
    public let jobTitleId: String?
    public let jobTitleValue: String?
    public let employmentIndustryId: String?
    public let employmentIndustryValue: String?
    
    enum CodingKeys: String, CodingKey {
        case jobTitleId = "job_title_id"
        case jobTitleValue = "job_title_value"
        case employmentIndustryId = "employment_industry_id"
        case employmentIndustryValue = "employment_industry_value"
    }
}

public struct KYCFourthStepResponse: Codable {
    public let name: String?
    public let countryOfEmploymentId: String?
    public let countryOfEmploymentValue: String?
    public let countryOfEmploymentCode: String?
    public let fullAddress: String?
    
    enum CodingKeys: String, CodingKey {
        case name
        case countryOfEmploymentId = "country_of_employment_id"
        case countryOfEmploymentValue = "country_of_employment_value"
        case countryOfEmploymentCode = "country_of_employment_code"
        case fullAddress = "full_address"
    }
}

public struct KYCFifthStepResponse: Codable {
    public let name: String?
    public let street: String?
    public let apartment: String?
    public let city: String?
    public let postalCode: String?
    public let countryOfEmploymentId: String?
    public let countryOfEmploymentValue: String?
    public let countryOfEmploymentCode: String?
    
    enum CodingKeys: String, CodingKey {
        case name
        case street
        case apartment
        case city
        case postalCode = "postal_code"
        case countryOfEmploymentId = "country_of_employment_id"
        case countryOfEmploymentValue = "country_of_employment_value"
        case countryOfEmploymentCode = "country_of_employment_code"
    }
}

public struct KYCSixthStepResponse: Codable {
    public let wealthSourceId: String?
    public let wealthSourceValue: String?
    
    enum CodingKeys: String, CodingKey {
        case wealthSourceId = "wealth_source_id"
        case wealthSourceValue = "wealth_source_value"
    }
}

// MARK: - KYC (new backend) Models

/// Body for `POST /kyc/pre-screening`. Field names match the backend (camelCase).
public struct KYCPreScreeningRequest: Codable {
    public let primaryCitizenship: String         // ISO country code, e.g. "PL"
    public let dualCitizenship: String?           // ISO country code or nil
    public let employmentStatus: String           // e.g. "SALARIED", "SELF_EMPLOYED", "UNEMPLOYED", "RETIRED", "STUDENT"
    public let employerName: String
    public let employerAddress: String
    public let fundsSources: [String]             // e.g. ["EMPLOYMENT_INCOME", "BUSINESS_INCOME", ...]
    public let fundsSourceDetails: String

    public init(
        primaryCitizenship: String,
        dualCitizenship: String?,
        employmentStatus: String,
        employerName: String,
        employerAddress: String,
        fundsSources: [String],
        fundsSourceDetails: String
    ) {
        self.primaryCitizenship = primaryCitizenship
        self.dualCitizenship = dualCitizenship
        self.employmentStatus = employmentStatus
        self.employerName = employerName
        self.employerAddress = employerAddress
        self.fundsSources = fundsSources
        self.fundsSourceDetails = fundsSourceDetails
    }
}

/// Response from `POST /kyc/session` — Ondato session created.
public struct KYCSessionResponse: Codable {
    public let sessionId: String       // pass to Ondato.sdk.setIdentityVerificationId(_:)
    public let redirectUrl: String     // hosted Ondato web URL fallback
}

/// Authoritative applicant state, mirrors `co.arvo.domain.kyc.model.ApplicantStatus`
/// from backend-core. The raw value is the exact string returned by the backend.
public enum KYCApplicantStatus: String, Codable {
    case draft = "DRAFT"
    case preScreeningFailed = "PRE_SCREENING_FAILED"
    case kycInProgress = "KYC_IN_PROGRESS"
    case kycRejected = "KYC_REJECTED"
    case pendingEdd = "PENDING_EDD"
    case eddRejected = "EDD_REJECTED"
    case approved = "APPROVED"
    case frozen = "FROZEN"
    case reVerificationRequired = "RE_VERIFICATION_REQUIRED"
}

/// Response from `GET /kyc/status` and `POST /kyc/pre-screening`.
public struct KYCStatusResponse: Codable {
    public let status: String          // raw enum string — see `applicantStatus` for typed access
    public let riskTier: String?
    public let ondatoRedirectUrl: String?
    public let verifiedAt: String?
    public let reVerificationDueAt: String?
    public let pendingEdd: Bool
    public let frozen: Bool

    /// Typed view of `status`. Returns `nil` if the backend introduces a value
    /// the client doesn't know about yet — callers should fall through gracefully.
    public var applicantStatus: KYCApplicantStatus? {
        return KYCApplicantStatus(rawValue: status)
    }
}

/// Item from `GET /kyc/blocked-countries`.
public struct KYCBlockedCountry: Codable {
    public let countryCode: String     // ISO code, e.g. "IR"
    public let countryName: String     // human-readable
}

/// Item from `GET /countries`. Mirrors backend `CountryResponse` DTO.
public struct CountryListItem: Codable, Identifiable, Hashable {
    public let countryCode: String     // ISO code, e.g. "IR"
    public let countryName: String     // human-readable

    public var id: String { countryCode }
}

/// Response from `GET /user/preferences` and `PUT /user/preferences`.
/// Mirrors `co.arvo.api.dto.user.UserPreferenceDto`.
public struct UserPreferenceResponse: Codable {
    public let displayCurrency: String   // ISO currency code, e.g. "AED"
}

public struct EmptyResponse: Codable {
    public init() {}
}

public struct ProfileCheckResponse: Codable {
    public let isProfileComplete: Bool
    public let profile: ProfileData?
    
    enum CodingKeys: String, CodingKey {
        case isProfileComplete = "is_profile_complete"
        case profile
    }
}

public struct ProfileData: Codable {
    public let email: String?
    public let firstName: String?
    public let lastName: String?
    public let phonePrefix: String?
    public let phoneNumber: String?
    public let residencyId: String?
    public let residencyValue: String?
    public let citizenshipId: String?
    public let citizenshipValue: String?
    public let birthdate: String?
    
    enum CodingKeys: String, CodingKey {
        case email
        case firstName = "first_name"
        case lastName = "last_name"
        case phonePrefix = "phone_prefix"
        case phoneNumber = "phone_number"
        case residencyId = "residency_id"
        case residencyValue = "residency_value"
        case citizenshipId = "citizenship_id"
        case citizenshipValue = "citizenship_value"
        case birthdate
    }
}

public struct UpdateProfileRequest: Codable {
    public let firstName: String
    public let lastName: String
    public let phonePrefix: String
    public let phoneNumber: String
    public let residencyId: String
    public let citizenshipId: String
    public let birthdate: String
    
    public init(
        firstName: String,
        lastName: String,
        phonePrefix: String,
        phoneNumber: String,
        residencyId: String,
        citizenshipId: String,
        birthdate: String
    ) {
        self.firstName = firstName
        self.lastName = lastName
        self.phonePrefix = phonePrefix
        self.phoneNumber = phoneNumber
        self.residencyId = residencyId
        self.citizenshipId = citizenshipId
        self.birthdate = birthdate
    }
    
    enum CodingKeys: String, CodingKey {
        case firstName = "first_name"
        case lastName = "last_name"
        case phonePrefix = "phone_prefix"
        case phoneNumber = "phone_number"
        case residencyId = "residency_id"
        case citizenshipId = "citizenship_id"
        case birthdate
    }
}

// MARK: - Dictionary Models

/// Dictionary value from edge functions (uses String ID, not UUID)
public struct KYCDictionaryValue: Codable {
    public let id: String
    public let value: String
    public let shortValue: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case value
        case shortValue = "short_value"
    }
}

// MARK: - Supabase Function Response Wrapper

private struct SupabaseFunctionResponse<T: Decodable>: Decodable {
    let ok: Bool
    let data: T?
    let error: String?
    let message: String?
    let status: Int?
    let requestId: String?
    
    enum CodingKeys: String, CodingKey {
        case ok
        case data
        case error
        case message
        case status
        case requestId
    }
}

// MARK: - Errors

public enum EdgeFunctionError: Error, LocalizedError {
    case noData(String)
    case invalidResponse(String)
    case functionNotFound(String)
    case networkError(String)
    /// HTTP error with status code and raw body (used by backend core calls).
    case httpError(statusCode: Int, body: String)

    public var errorDescription: String? {
        switch self {
        case .noData(let message):
            return "No Data Error: \(message)"
        case .invalidResponse(let message):
            return "Invalid Response Error: \(message)"
        case .functionNotFound(let message):
            return "Function Not Found Error: \(message)"
        case .networkError(let message):
            return "Network Error: \(message)"
        case .httpError(let statusCode, let body):
            return "HTTP \(statusCode): \(body)"
        }
    }
}

