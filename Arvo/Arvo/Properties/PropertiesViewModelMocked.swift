//
//  PropertiesViewModelMocked.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import Foundation
import DesignSystem

// MARK: - Properties View Model Mocked
class PropertiesViewModelMocked: PropertiesViewModelProtocol {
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
        
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.properties = self.mockProperties
            self.isLoading = false
        }
    }
    
    func refreshProperties() {
        loadProperties()
    }
    
    func togglePropertyLike(propertyId: UUID) {
        // Handle like action
        print("Liked property: \(propertyId.uuidString)")
        // In a real implementation, this would update the property's like status
    }
    
    func selectProperty(propertyId: UUID) {
        // Handle property selection
        print("Selected property: \(propertyId.uuidString)")
        // In a real implementation, this would navigate to property details
    }
    
    // MARK: - Mock Data
    var mockProperties: [PropertyCardModel] {
        [
            PropertyCardModel.mockedFirstProperty,
            PropertyCardModel.mockedSecondProperty,
            PropertyCardModel.mockedThirdProperty,
            PropertyCardModel.mockedForthProperty,
            PropertyCardModel.mockedFifthProperty
        ]
    }
}
