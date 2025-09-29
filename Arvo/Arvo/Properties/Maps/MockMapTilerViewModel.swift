//
//  MockMapTilerViewModel.swift
//  Arvo
//
//  Created by Farid Shabonov on 24.09.2025.
//

import MapTilerSDK
import MapKit
import DesignSystem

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
            PropertyCardModel.mockedFirstProperty,
            PropertyCardModel.mockedSecondProperty,
            PropertyCardModel.mockedThirdProperty,
            PropertyCardModel.mockedForthProperty,
            PropertyCardModel.mockedFifthProperty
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
        // Mock implementation - just clear the arrays
        mapItems.removeAll()
        customAnnotations.removeAll()
    }
    
    override func selectPropertyAtCoordinate(_ coordinate: CLLocationCoordinate2D) async {
        // Mock implementation - delegate to parent
        await super.selectPropertyAtCoordinate(coordinate)
    }
    
    override func findClosestProperty(to coordinate: CLLocationCoordinate2D) async -> PropertyCardModel? {
        // Mock implementation - delegate to parent
        return await super.findClosestProperty(to: coordinate)
    }
}
