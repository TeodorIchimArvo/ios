//
//  MapTilerView.swift
//  Arvo
//
//  Created by Farid Shabonov on 17.09.2025.
//

import MapTilerSDK
import SwiftUI
import MapKit
import CoreLocation

// MARK: - Enhanced MapTilesView with MapTiler SDK Features
struct MapTilerView: View {
    @Binding var path: [PropertiesNavigation]
    @StateObject private var viewModel: MapTilerViewModel
    @State private var mapContainerKey = UUID()

    init(path: Binding<[PropertiesNavigation]>, viewModel: MapTilerViewModel? = nil) {
        self._path = path
        self._viewModel = StateObject(wrappedValue: viewModel ?? MapTilerViewModel())
    }

    var body: some View {
        ZStack {
            // Main Map View
            MTMapViewContainer(map: viewModel.mapView, onMapReady: nil, onMapInitialized: {
                // Map is ready, load properties and markers
                viewModel.loadProperties()

                // Set up annotation tap handler
                viewModel.onAnnotationTapped = { property in
                    print("🚀 MapTilerView: Navigating to property details for: \(property.title)")
                    path.append(.propertyDetails(propertyCard: property))
                }

                // Set up zoom level monitoring
                Task {
                    await setupZoomLevelMonitoring()
                }
            }, onMarkerTapped: { coordinate in
                // Handle marker tap by finding the closest property and navigating
                Task {
                    if let property = await viewModel.findClosestProperty(to: coordinate) {
                        path.append(.propertyDetails(propertyCard: property))
                    }
                }
            })
            .id(mapContainerKey)
            .ignoresSafeArea()
            
            // Overlay Controls
            VStack {
                // Top Controls
                HStack {
                    // Reset Camera Button
                    Button(action: { viewModel.resetCamera() }) {
                        Image(systemName: "house.fill")
                            .foregroundColor(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.black.opacity(0.7))
                            .clipShape(Circle())
                    }
                    .safeAreaPadding(.horizontal, 20)
                    .safeAreaPadding(.vertical, 40)
                    .frame(alignment: .trailing)
                    
                    Spacer()
                    
                    // Loading Indicator
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .frame(width: 44, height: 44)
                            .background(Color.black.opacity(0.7))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                
                Spacer()
                
                // Bottom Controls
                VStack(spacing: 12) {
                    // Property Count
                    HStack {
                        Image(systemName: "house.fill")
                            .foregroundColor(.primary)
                        Text("\(viewModel.properties.count) Properties")
                            .font(.caption)
                            .foregroundColor(.primary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.9))
                    .clipShape(Capsule())
                    
                    // Error Message
                    if let errorMessage = viewModel.errorMessage {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.red)
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.9))
                        .clipShape(Capsule())
                    }
                }
                .padding(.bottom, 16)
            }
        }
        .onAppear {
            // Force refresh the map container when view appears
            // This ensures the map is re-added to the view hierarchy after coming back from detail view
            mapContainerKey = UUID()
        }
    }
    
    // MARK: - Private Methods
    
    private func setupZoomLevelMonitoring() async {
        // Monitor zoom level changes using a timer
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            Task {
                // Get current zoom level from map camera
                let currentZoom = await viewModel.mapView.getZoom()
                if abs(currentZoom - viewModel.currentZoomLevel) > 0.1 {
                    await MainActor.run {
                        viewModel.updateAnnotationsForZoom(currentZoom)
                    }
                }
            }
        }
    }
}

// MARK: - Preview
#Preview {
    MapTilerView(path: .constant([]))
}

#Preview("With Mock Data") {
    MapTilerView(path: .constant([]), viewModel: MockMapTilerViewModel())
}

