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

// MARK: - Property Detail View Model
class PropertyDetailViewModel: PropertyDetailViewModelProtocol {

    // MARK: - Published Properties
    @Published var property: PropertyDetailsModel?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var showShareSheet: Bool = false
    @Published var showMapPopup: Bool = false
    @Published var selectedImageIndex: Int = 0
    
    // Investment data for funded_closed properties
    @Published var investmentData: PropertyInvestmentResponse?
    @Published var isLoadingInvestment: Bool = false
    @Published var investors: [PropertyInvestor] = []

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
        self.propertyId = cardModel.id

        Task {
            do {
                // Convert UUID to string - UUID.uuidString produces lowercase format (e.g., "550e8400-e29b-41d4-a716-446655440000")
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
                var propertyModel = PropertyDetailsModel(from: apiDetails)
                self.supplementWithMockData(&propertyModel)
                await MainActor.run {
                    self.property = propertyModel
                    // Reset image index when property loads
                    self.selectedImageIndex = 0
                    self.isLoading = false
                    self.populateMockInvestors(for: propertyModel)
                }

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
                        print("⚠️ PropertyDetailViewModel: API failed, using mock data. Error: \(error.localizedDescription)")
                    #else
                        self.errorMessage = error.localizedDescription
                        self.isLoading = false
                        print("❌ PropertyDetailViewModel: Failed to load property details: \(error.localizedDescription)")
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
            do {
                let propertyIdString = propertyId.uuidString
                let apiDetails = try await PropertiesService.shared.fetchPropertyDetails(id: propertyIdString)
                var propertyModel = PropertyDetailsModel(from: apiDetails)
                self.supplementWithMockData(&propertyModel)
                await MainActor.run {
                    self.property = propertyModel
                    // Reset image index when property loads
                    self.selectedImageIndex = 0
                    self.isLoading = false
                    self.populateMockInvestors(for: propertyModel)
                }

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
                        print("⚠️ PropertyDetailViewModel: API failed, using mock data. Error: \(error.localizedDescription)")
                    #else
                        self.errorMessage = error.localizedDescription
                        self.isLoading = false
                        print("❌ PropertyDetailViewModel: Failed to load property details: \(error.localizedDescription)")
                    #endif
                }
            }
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
        guard let propertyId = propertyId else { return }
        guard let property = property, property.fundingStatus.isFunded else { return }
        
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
