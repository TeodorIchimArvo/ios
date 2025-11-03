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
/// Reuses the existing map view from the main screen with all polygons already loaded
struct PropertyDetailMapView: View {
    let propertyCard: PropertyCardModel
    let mapView: MTMapView
    let onClose: () -> Void

    @StateObject private var viewModel: PropertyDetailMapViewModel

    init(propertyCard: PropertyCardModel, mapView: MTMapView, onClose: @escaping () -> Void) {
        self.propertyCard = propertyCard
        self.mapView = mapView
        self.onClose = onClose
        self._viewModel = StateObject(
            wrappedValue: PropertyDetailMapViewModel(
                propertyCard: propertyCard,
                mapView: mapView
            )
        )
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            // MapTiler view - reuses existing map with all polygons already loaded
            MTMapViewContainer(
                map: viewModel.mapView,
                onMapReady: {
                    viewModel.flyToProperty()
                },
                onMapInitialized: {
                    // Map is already initialized with polygons from main view
                    // Just ensure we're centered on the property
                    viewModel.flyToProperty()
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
        .overlay(alignment: .bottom) {
            PrimaryButton(
                title: "Return to Center",
                style: .primary,
                state: .normal,
                action: {
                    viewModel.returnToCenter()
                }
            )
            .padding(.bottom, 24)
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
    
    // Same default center as main map (Burj Khalifa)
    private let defaultCenter = CLLocationCoordinate2D(latitude: 25.1972, longitude: 55.2744)
    private let defaultZoom: Double = 10.0

    init(propertyCard: PropertyCardModel, mapView: MTMapView) {
        self.propertyCard = propertyCard
        self.mapView = mapView
    }

    func flyToProperty() {
        isLoading = true

        // Fly to the selected property location
        // Building polygons and annotations are already present from main map
        Task { @MainActor in
            var options = MTFlyToOptions()
            options.minZoom = 18.5
            await mapView.flyTo(
                propertyCard.coordinate,
                options: options,
                animationOptions: nil
            )

            await MainActor.run {
                self.isLoading = false
            }

            print("✅ Flew to property at: \(propertyCard.coordinate.latitude), \(propertyCard.coordinate.longitude)")
        }
    }
    
    /// Return to default center position (Burj Khalifa)
    func returnToCenter() {
        isLoading = true
        
        Task { @MainActor in
            let options = MTFlyToOptions()
            await mapView.flyTo(
                defaultCenter,
                options: options,
                animationOptions: nil
            )
            
            await MainActor.run {
                self.isLoading = false
            }
            
            print("✅ Returned to center (Burj Khalifa): \(defaultCenter.latitude), \(defaultCenter.longitude)")
        }
    }
}
