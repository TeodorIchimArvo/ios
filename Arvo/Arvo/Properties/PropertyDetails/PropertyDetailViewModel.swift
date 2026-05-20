//
//  PropertyDetailViewModel.swift
//  Arvo
//
//  Created by Farid Shabonov on 14.09.2025.
//

import DesignSystem
import Foundation
import Networking
import SwiftUI

// MARK: - Mapping Errors

enum PropertyDetailMappingError: Error, LocalizedError {
    case invalidId(String)

    var errorDescription: String? {
        switch self {
        case let .invalidId(raw):
            return "Property id \(raw) is not a valid UUID"
        }
    }
}

// MARK: - Property Detail View Model

class PropertyDetailViewModel: PropertyDetailViewModelProtocol {
    // MARK: - Published Properties

    @Published var property: PropertyDetailsModel?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showShareSheet: Bool = false
    @Published var showMapPopup: Bool = false
    @Published var selectedImageIndex: Int = 0

    // Investment data for funded_closed properties
    @Published var investmentData: PropertyInvestmentResponse?
    @Published var isLoadingInvestment: Bool = false
    @Published var investors: [PropertyInvestor] = []

    /// Companion payload from the Arvo backend-core `GET /properties/{id}`
    /// endpoint. Populated alongside the primary Supabase-Edge detail fetch
    /// but does not drive UI today — kept as a side-by-side source for
    /// future merge work without disrupting existing flows.
    @Published var backendCoreDetails: BackendCorePropertyDetails?

    // MARK: - Private Properties

    private var propertyId: UUID?

    // MARK: - Initialization

    init(propertyId: UUID? = nil) {
        self.propertyId = propertyId
        if let propertyId {
            loadProperty(by: propertyId)
        }
    }

    // MARK: - Methods

    func loadProperty(from cardModel: PropertyCardModel) {
        isLoading = true
        errorMessage = nil
        propertyId = cardModel.id

        Task {
            // Route backend-core cards to backend-core detail first. If it
            // succeeds we render its payload and stop; if it fails we drop
            // into the Supabase Edge / mock fallback path below.
            if cardModel.apiSource == .backendCore {
                if await self.loadFromBackendCore(propertyId: cardModel.id) {
                    return
                }
            }

            do {
                // Convert UUID to string - UUID.uuidString produces lowercase format (e.g.,
                // "550e8400-e29b-41d4-a716-446655440000")
                // This should match the format returned by the API
                let propertyIdString = cardModel.id.uuidString

                // Verify UUID is valid and in correct format before making request
                guard UUID(uuidString: propertyIdString) != nil else {
                    await MainActor.run {
                        self.errorMessage = "Invalid property ID format: \(propertyIdString)"
                        self.isLoading = false
                    }
                    return
                }

                // Verify UUID string format (should be 36 characters: 8-4-4-4-12)
                guard propertyIdString.count == 36, propertyIdString.filter({ $0 == "-" }).count == 4 else {
                    await MainActor.run {
                        self.errorMessage = "Invalid property ID format: \(propertyIdString) (expected UUID format)"
                        self.isLoading = false
                    }
                    return
                }

                let apiDetails = try await PropertiesService.shared.fetchPropertyDetails(id: propertyIdString)
                guard var propertyModel = PropertyDetailsModel(from: apiDetails) else {
                    throw PropertyDetailMappingError.invalidId(apiDetails.id)
                }
                self.supplementWithMockData(&propertyModel)
                await MainActor.run {
                    self.property = propertyModel
                    // Reset image index when property loads
                    self.selectedImageIndex = 0
                    self.isLoading = false
                    self.populateMockInvestors(for: propertyModel)
                }

                // Side-by-side analytics + backend-core companion details.
                self.fetchBackendCoreCompanion(propertyId: cardModel.id)

                // Load investment data if property is fully funded
                if propertyModel.fundingStatus.isFunded {
                    await loadInvestmentData()
                }
            } catch {
                await MainActor.run {
                    #if DEBUG
                        // Fall back to mock data in development when API is unavailable
                        let mockProperty = PropertyDetailsModel.mockProperty
                        self.property = mockProperty
                        self.selectedImageIndex = 0
                        self.isLoading = false
                        self.populateMockInvestors(for: mockProperty)
                        print(
                            "⚠️ PropertyDetailViewModel: API failed, using mock data. Error: \(error.localizedDescription)"
                        )
                    #else
                        self.errorMessage = error.localizedDescription
                        self.isLoading = false
                        print(
                            "❌ PropertyDetailViewModel: Failed to load property details: \(error.localizedDescription)"
                        )
                    #endif
                }
            }
        }
    }

    func loadProperty(by propertyId: UUID) {
        isLoading = true
        errorMessage = nil
        self.propertyId = propertyId

        Task {
            // Deep-link / restored-navigation entry: we no longer have the
            // originating PropertyCardModel and therefore no `apiSource`
            // tag. Try the backend-core endpoint first so backend-core
            // ids resolve correctly; on any failure the existing
            // Supabase Edge / mock fallback path takes over below.
            if await self.loadFromBackendCore(propertyId: propertyId) {
                return
            }

            do {
                let propertyIdString = propertyId.uuidString
                let apiDetails = try await PropertiesService.shared.fetchPropertyDetails(id: propertyIdString)
                guard var propertyModel = PropertyDetailsModel(from: apiDetails) else {
                    throw PropertyDetailMappingError.invalidId(apiDetails.id)
                }
                self.supplementWithMockData(&propertyModel)
                await MainActor.run {
                    self.property = propertyModel
                    // Reset image index when property loads
                    self.selectedImageIndex = 0
                    self.isLoading = false
                    self.populateMockInvestors(for: propertyModel)
                }

                // Side-by-side analytics + backend-core companion details.
                self.fetchBackendCoreCompanion(propertyId: propertyId)

                // Load investment data if property is fully funded
                if propertyModel.fundingStatus.isFunded {
                    await loadInvestmentData()
                }
            } catch {
                await MainActor.run {
                    #if DEBUG
                        let mockProperty = PropertyDetailsModel.mockProperty
                        self.property = mockProperty
                        self.selectedImageIndex = 0
                        self.isLoading = false
                        self.populateMockInvestors(for: mockProperty)
                        print(
                            "⚠️ PropertyDetailViewModel: API failed, using mock data. Error: \(error.localizedDescription)"
                        )
                    #else
                        self.errorMessage = error.localizedDescription
                        self.isLoading = false
                        print(
                            "❌ PropertyDetailViewModel: Failed to load property details: \(error.localizedDescription)"
                        )
                    #endif
                }
            }
        }
    }

    /// Side-by-side fetch from the Arvo backend-core endpoints. Records a
    /// click (analytics, 204) and pulls the backend-core companion details
    /// payload into `backendCoreDetails`. Failures are logged and never
    /// surfaced — the primary Supabase-Edge flow always wins.
    /// Loads detail from backend-core (`GET /properties/{id}`) and renders
    /// it as the primary `PropertyDetailsModel`. Returns `true` when the
    /// load succeeded so the caller can stop. On any failure (404, decode,
    /// network) returns `false` so the caller falls back to the Supabase
    /// Edge path.
    private func loadFromBackendCore(propertyId: UUID) async -> Bool {
        guard let companion = await Self.fetchBackendCoreDetails(propertyId: propertyId) else {
            return false
        }
        let model = PropertyDetailsModel(fromBackendCore: companion, fallbackId: propertyId)
        await MainActor.run {
            self.property = model
            self.backendCoreDetails = companion
            self.selectedImageIndex = 0
            self.isLoading = false
            self.populateMockInvestors(for: model)
        }
        #if DEBUG
        print(
            "📦 PropertyDetailViewModel: backend-core details rendered for \(propertyId.uuidString) — title=\(companion.title ?? "nil")"
        )
        #endif
        // TODO: backend-core does not yet expose a per-investor investment
        // payload — `PropertiesService.fetchPropertyInvestment` is Edge-only
        // and would 404 for backend-core ids. Funded backend-core cards
        // therefore render without the "your investment" panel until the
        // backend exposes an equivalent endpoint. Tracked in PR review.
        return true
    }

    private func fetchBackendCoreCompanion(propertyId: UUID) {
        Task { [weak self] in
            guard let self else { return }
            guard let companion = await Self.fetchBackendCoreDetails(propertyId: propertyId) else { return }
            await MainActor.run { [weak self] in
                self?.backendCoreDetails = companion
            }
        }
    }

    /// Shared helper: fires the analytics click (fire-and-forget) and
    /// returns the backend-core details payload, or `nil` if the GET
    /// failed. Used by both the primary `loadFromBackendCore` path and
    /// the side-by-side `fetchBackendCoreCompanion`.
    private static func fetchBackendCoreDetails(propertyId: UUID) async -> BackendCorePropertyDetails? {
        // Fire-and-forget click analytics — never blocks the details fetch.
        Task {
            do {
                try await EdgeFunctionsService.shared.recordPropertyClick(propertyId: propertyId)
            } catch {
                #if DEBUG
                print("⚠️ PropertyDetailViewModel: recordPropertyClick failed: \(error.localizedDescription)")
                #endif
            }
        }
        do {
            return try await EdgeFunctionsService.shared.getBackendCorePropertyDetails(propertyId: propertyId)
        } catch {
            #if DEBUG
            print(
                "⚠️ PropertyDetailViewModel: backend-core details unavailable for \(propertyId.uuidString): \(error.localizedDescription)"
            )
            #endif
            return nil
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

    // MARK: - Investment Data

    /// Load investment data for the current property
    /// Only loads if property status is funded_closed
    func loadInvestmentData() async {
        guard let propertyId else { return }
        guard let property, property.fundingStatus.isFunded else { return }

        await MainActor.run {
            self.isLoadingInvestment = true
        }

        do {
            let response = try await PropertiesService.shared.fetchPropertyInvestment(id: propertyId.uuidString)
            await MainActor.run {
                self.investmentData = response
                self.isLoadingInvestment = false
            }
        } catch {
            await MainActor.run {
                self.isLoadingInvestment = false
            }
            // Silently fail - investment data is optional
        }
    }

    // MARK: - Mock Data

    /// Supplements API-loaded property with values from mock data for fields the API doesn't provide yet
    private func supplementWithMockData(_ property: inout PropertyDetailsModel) {
        #if DEBUG
            if property.discountToValuation == nil {
                property.discountToValuation = PropertyDetailsModel.mockProperty.discountToValuation
            }
            if property.documents.isEmpty {
                property.documents = PropertyDetailsModel.mockProperty.documents
            }
        #endif
    }

    private func populateMockInvestors(for propertyModel: PropertyDetailsModel) {
        #if DEBUG
            if propertyModel.fundingStatus.isFunded, propertyModel.investorPortfolio != nil {
                investors = PropertyInvestor.mockFundedInvestors
            } else {
                investors = PropertyInvestor.mockNonFundedInvestors
            }
        #endif
    }
}
