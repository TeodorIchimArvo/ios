//
//  PropertiesViewModel.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import Foundation
import DesignSystem
import Networking

// MARK: - Properties View Model
class PropertiesViewModel: PropertiesViewModelProtocol {
    // MARK: - Published Properties
    @Published var properties: [PropertyCardModel] = []
    @Published var selectedStatus: PropertyStatus = .available
    @Published var selectedStrategy: InvestmentStrategy? = nil  // nil means show all strategies
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    // MARK: - Computed Properties
    var filteredProperties: [PropertyCardModel] {
        return properties.filter { property in
            // Filter by status
            let statusMatch: Bool
            switch selectedStatus {
            case .available:
                // Available includes "available" and "funding" (still being funded)
                statusMatch = property.fundingStatusText == "available" || property.fundingStatusText == "funding"
            case .funded:
                statusMatch = property.fundingStatusText == "funded"
            case .exited:
                statusMatch = property.fundingStatusText == "exited" || property.exitedData != nil
            }

            // Filter by investment strategy (if selected)
            let strategyMatch: Bool
            if let strategy = selectedStrategy {
                strategyMatch = property.investmentStrategy == strategy
            } else {
                strategyMatch = true  // No strategy filter, show all
            }

            return statusMatch && strategyMatch
        }
    }
    
    // MARK: - Initialization
    init() {
        loadProperties()
    }
    
    // MARK: - Methods
    func loadProperties() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                // Use new API contract (V2)
                let response = try await PropertiesService.shared.fetchPropertiesListV2()
                
                // Convert to PropertyCardModel array
                let properties = response.data.map { PropertyCardModel(from: $0) }
                
                // Extract viewed IDs from backend
                let viewedIds = Set(response.data.filter { $0.viewed }.compactMap { UUID(uuidString: $0.id) })
                
                // Update properties array and merge viewed status on main actor
                await MainActor.run {
                    // Merge with ViewedPropertiesManager (backend takes precedence)
                    ViewedPropertiesManager.shared.mergeBackendViewedStatus(viewedIds)
                    
                    self.properties = properties
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    func refreshProperties() {
        loadProperties()
    }
    
    func togglePropertyLike(propertyId: UUID) {
        // Handle like action
        print("Liked property: \(propertyId.uuidString)")
        // In a real implementation, this would update the property's like status via API
    }
    
    func selectProperty(propertyId: UUID) {
        // Handle property selection
        print("Selected property: \(propertyId.uuidString)")
        // In a real implementation, this would navigate to property details
    }
}
