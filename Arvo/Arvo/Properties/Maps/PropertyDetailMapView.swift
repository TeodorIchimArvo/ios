//
//  PropertyDetailMapView.swift
//  Arvo
//
//  Created by Farid Shabonov on 19.10.2025.
//

import MapTilerSDK
import SwiftUI
import MapKit
import CoreLocation
import DesignSystem

// MARK: - Property Detail Map View
/// A simple map view for showing a single property location in detail popup
/// No header, no footer - just the map with property marker and building polygon
struct PropertyDetailMapView: View {
    let propertyCard: PropertyCardModel
    let onClose: () -> Void

    @StateObject private var viewModel: PropertyDetailMapViewModel

    init(propertyCard: PropertyCardModel, onClose: @escaping () -> Void) {
        self.propertyCard = propertyCard
        self.onClose = onClose
        self._viewModel = StateObject(
            wrappedValue: PropertyDetailMapViewModel(
                propertyCard: propertyCard
            )
        )
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            // MapTiler view
            MTMapViewContainer(
                map: viewModel.mapView,
                onMapReady: {
                    viewModel.setupMap()
                },
                onMapInitialized: {
                    viewModel.addPropertyMarkerAndPolygon()
                }
            )

            // Close button overlay (top-right corner)
            Button(action: {
                onClose()
            }) {
                Image.mapSizeDown
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 36, height: 36)
            }
            .padding(20)

            // Loading indicator
            if viewModel.isLoading {
                VStack {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .frame(width: 44, height: 44)
                        .background(Color.black.opacity(0.7))
                        .clipShape(Circle())
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Property Detail Map ViewModel
@MainActor
class PropertyDetailMapViewModel: ObservableObject {
    @Published var isLoading = false
    
    private(set) var mapView: MTMapView
    private let propertyCard: PropertyCardModel
    private let mapTilerManager: MapTilerManager
    private var annotation: PropertyAnnotationView?
    
    init(propertyCard: PropertyCardModel) {
        self.propertyCard = propertyCard
        
        // Configure MapTiler SDK
        MapTilerConfig.configure()
        
        // Create map options centered on property
        let options = MTMapOptions(
            center: propertyCard.coordinate,
            zoom: 18.5 // Closer zoom for single property with building
        )
        
        // Initialize map view
        let initialFrame = CGRect(x: 0, y: 0, width: 375, height: 500)
        self.mapView = MTMapView(
            frame: initialFrame,
            options: options,
            referenceStyle: .custom(URL(string: "https://api.maptiler.com/maps/01997116-2e88-7000-9841-29e360371dbe/style.json?key=AcilJw4VawrGoLFti3DD")!)
        )
        
        // Initialize MapTiler manager
        self.mapTilerManager = MapTilerManager(mapView: self.mapView)
    }
    
    func setupMap() {
        isLoading = true
        
        // Use flyTo to center camera on property (correct MapTiler API)
        Task { @MainActor in
            var options = MTFlyToOptions()
            options.minZoom = 18.5
            await mapView.flyTo(
                propertyCard.coordinate,
                options: options,
                animationOptions: nil
            )
        }
    }
    
    func addPropertyMarkerAndPolygon() {
        Task { @MainActor in
            // First, add building polygon for the property
            await addBuildingPolygon()
            
            // Then add property annotation
            await addPropertyAnnotation()
            
            await MainActor.run {
                self.isLoading = false
            }
        }
    }
    
    private func addBuildingPolygon() async {
        // Find and highlight the building polygon at property location
        if let buildingCoordinates = await mapTilerManager.findBuildingInGeoJSON(at: propertyCard.coordinate) {
            // Add highlighted polygon for this specific building
            await addHighlightedPolygon(coordinates: buildingCoordinates)
            print("✅ Added building polygon for property at: \(propertyCard.coordinate.latitude), \(propertyCard.coordinate.longitude)")
        } else {
            print("⚠️ No building polygon found at property location")
        }
    }
    
    private func addHighlightedPolygon(coordinates: [CLLocationCoordinate2D]) async {
        guard let style = mapView.style else { return }
        
        // Create GeoJSON for the single building
        let geoJSON: [String: Any] = [
            "type": "FeatureCollection",
            "features": [
                [
                    "type": "Feature",
                    "geometry": [
                        "type": "Polygon",
                        "coordinates": [coordinates.map { [$0.longitude, $0.latitude] }]
                    ],
                    "properties": [:]
                ]
            ]
        ]
        
        guard let jsonData = try? JSONSerialization.data(withJSONObject: geoJSON),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            return
        }
        
        // Add source for highlighted building (following existing pattern)
        let sourceId = "property-building-source"
        let source = MTGeoJSONSource(
            identifier: sourceId,
            jsonString: jsonString
        )
        
        do {
            try await style.addSource(source)
            
            // Use reusable styling method for consistent appearance
            // This applies: shadow layer (black 24%), peach fill (#FFB796), white 3pt border
            try await mapTilerManager.addBuildingLayers(
                to: sourceId,
                layerPrefix: "property-building"
            )
            
            print("✅ Added highlighted building polygon with consistent styling")
        } catch {
            print("❌ Error adding building polygon: \(error)")
        }
    }
    
    private func addPropertyAnnotation() async {
        // Create custom annotation view using the actual property card
        let annotation = PropertyAnnotationView(propertyCard: propertyCard) {
            // No action needed for detail view popup
        }
        
        // Add annotation to map using the correct API
        await annotation.addTo(mapView)
        
        // Store reference
        await MainActor.run {
            self.annotation = annotation
        }
        
        print("✅ Added property annotation at: \(propertyCard.coordinate.latitude), \(propertyCard.coordinate.longitude)")
    }
}
