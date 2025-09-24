//
//  MockMapTilerViewModel.swift
//  Arvo
//
//  Created by Farid Shabonov on 24.09.2025.
//

import MapTilerSDK
import MapKit

// MARK: - Mock ViewModel for Testing
@MainActor
final class MockMapTilerViewModel: MapTilerViewModel {
    static let shared = MockMapTilerViewModel()
    
    override init() {
        super.init()
    }
    
    override func loadProperties() {
        // Mock implementation - load some test data
        properties = [
            PropertyData(
                coordinate: CLLocationCoordinate2D(latitude: 25.2048, longitude: 55.2708),
                title: "Mock Property 1",
                subtitle: "Downtown Dubai",
                price: "AED 10,000/month",
                type: .apartment,
                features: ["2 Bedrooms", "1 Bathroom", "Test Feature"]
            ),
            PropertyData(
                coordinate: CLLocationCoordinate2D(latitude: 25.1972, longitude: 55.2744),
                title: "Mock Property 2",
                subtitle: "Burj Khalifa Area",
                price: "AED 15,000/month",
                type: .penthouse,
                features: ["3 Bedrooms", "2 Bathrooms", "City View"]
            ),
            PropertyData(
                coordinate: CLLocationCoordinate2D(latitude: 25.2284, longitude: 55.2603),
                title: "Mock Property 3",
                subtitle: "Dubai Marina",
                price: "AED 12,000/month",
                type: .villa,
                features: ["4 Bedrooms", "3 Bathrooms", "Marina View"]
            ),
            PropertyData(
                coordinate: CLLocationCoordinate2D(latitude: 25.0657, longitude: 55.1713),
                title: "Mock Property 4",
                subtitle: "JBR",
                price: "AED 8,000/month",
                type: .townhouse,
                features: ["2 Bedrooms", "2 Bathrooms", "Beach Access"]
            )
        ]
        
        addMarkers()
        Task {
            await mapTilerManager.addBuildingPolygonsToMap()
        }
        isLoading = false
    }
    
    override func resetCamera() {
        super.resetCamera()
    }
    
    override func addMarkers() {
        super.addMarkers()
    }
    
    override func removeAllMarkers() {
        // Mock implementation - just clear the array
        mapItems.removeAll()
    }
    
    override func selectPropertyAtCoordinate(_ coordinate: CLLocationCoordinate2D) async {
        // Mock implementation - delegate to parent
        await super.selectPropertyAtCoordinate(coordinate)
    }
    
    override func findClosestProperty(to coordinate: CLLocationCoordinate2D) async -> PropertyData? {
        // Mock implementation - delegate to parent
        return await super.findClosestProperty(to: coordinate)
    }
}
