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
    
    func togglePropertyLike(propertyId: String) {
        // Handle like action
        print("Liked property: \(propertyId)")
        // In a real implementation, this would update the property's like status
    }
    
    func selectProperty(propertyId: String) {
        // Handle property selection
        print("Selected property: \(propertyId)")
        // In a real implementation, this would navigate to property details
    }
    
    // MARK: - Mock Data
    private var mockProperties: [PropertyCardModel] {
        [
            PropertyCardModel(
                id: "1",
                title: "1BR Apartment, Tower A, Downtown",
                specifications: "1 Bed | Rented | 1,001 Sq Ft.",
                location: "Dubai",
                price: "AED 1,168,000",
                netRentalYield: "6.44%",
                capitalAppreciation: "9.86%",
                fiveYearReturn: "48.51%",
                fundingPercentage: 69.0,
                fundingStatusText: "funded",
                likesCount: 153,
                imageNames: ["property1", "property1_2", "property1_3"],
                investmentStrategy: .capitalAppreciation,
                distanceFromBurjKhalifa: "1.45 km away from Burj Khalifa"
            ),
            PropertyCardModel(
                id: "2",
                title: "2BR Apartment, Tower B, Marina",
                specifications: "2 Bed | Available | 1,500 Sq Ft.",
                location: "Dubai",
                price: "AED 2,200,000",
                netRentalYield: "5.8%",
                capitalAppreciation: "12.3%",
                fiveYearReturn: "52.1%",
                fundingPercentage: 45.0,
                fundingStatusText: "funded",
                likesCount: 89,
                imageNames: ["property2", "property2_2"],
                investmentStrategy: .balanced,
                distanceFromBurjKhalifa: "3.2 km away from Burj Khalifa"
            ),
            PropertyCardModel(
                id: "3",
                title: "Studio Apartment, Tower C, Business Bay",
                specifications: "Studio | Rented | 650 Sq Ft.",
                location: "Dubai",
                price: "AED 850,000",
                netRentalYield: "7.2%",
                capitalAppreciation: "8.1%",
                fiveYearReturn: "41.3%",
                fundingPercentage: 78.0,
                fundingStatusText: "funded",
                likesCount: 234,
                imageNames: ["property3"],
                investmentStrategy: .highYield,
                distanceFromBurjKhalifa: "2.1 km away from Burj Khalifa"
            ),
            PropertyCardModel(
                id: "4",
                title: "3BR Apartment, Tower D, JBR",
                specifications: "3 Bed | Available | 2,200 Sq Ft.",
                location: "Dubai",
                price: "AED 3,500,000",
                netRentalYield: "4.9%",
                capitalAppreciation: "15.2%",
                fiveYearReturn: "58.7%",
                fundingPercentage: 32.0,
                fundingStatusText: "funded",
                likesCount: 67,
                imageNames: ["property4", "property4_2", "property4_3", "property4_4"],
                investmentStrategy: .capitalAppreciation,
                distanceFromBurjKhalifa: "8.5 km away from Burj Khalifa"
            ),
            PropertyCardModel(
                id: "5",
                title: "1BR Apartment, Tower E, Downtown",
                specifications: "1 Bed | Rented | 950 Sq Ft.",
                location: "Dubai",
                price: "AED 1,100,000",
                netRentalYield: "6.8%",
                capitalAppreciation: "10.4%",
                fiveYearReturn: "49.2%",
                fundingPercentage: 85.0,
                fundingStatusText: "funded",
                likesCount: 198,
                imageNames: ["property5", "property5_2"],
                investmentStrategy: .balanced,
                distanceFromBurjKhalifa: "0.8 km away from Burj Khalifa"
            )
        ]
    }
}
