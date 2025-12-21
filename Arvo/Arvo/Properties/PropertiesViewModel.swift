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
    @Published var selectedStrategy: InvestmentStrategy = .capitalAppreciation
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    // MARK: - Computed Properties
    var filteredProperties: [PropertyCardModel] {
        return properties.filter { property in
            // Filter by status (for now, all properties are available)
            // In a real app, this would filter based on actual property status
            return true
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
