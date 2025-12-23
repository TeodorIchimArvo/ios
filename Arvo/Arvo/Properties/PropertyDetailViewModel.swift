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
                let propertyModel = PropertyDetailsModel(from: apiDetails)
                await MainActor.run {
                    self.property = propertyModel
                    // Reset image index when property loads
                    self.selectedImageIndex = 0
                    self.isLoading = false
                }
                
                // Load investment data if property is funded_closed
                if propertyModel.status.lowercased().contains("funded_closed") {
                    await loadInvestmentData()
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                    print("❌ PropertyDetailViewModel: Failed to load property details: \(error.localizedDescription)")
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
                let propertyModel = PropertyDetailsModel(from: apiDetails)
                await MainActor.run {
                    self.property = propertyModel
                    // Reset image index when property loads
                    self.selectedImageIndex = 0
                    self.isLoading = false
                }
                
                // Load investment data if property is funded_closed
                if propertyModel.status.lowercased().contains("funded_closed") {
                    await loadInvestmentData()
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                    print("❌ PropertyDetailViewModel: Failed to load property details: \(error.localizedDescription)")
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
        guard let property = property, property.status.lowercased().contains("funded_closed") else { return }
        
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
}
