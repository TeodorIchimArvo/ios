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
                let response = try await PropertiesService.shared.fetchPropertiesList()
                await MainActor.run {
                    self.properties = response.items.map { PropertyCardModel(from: $0) }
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
