//
//  MapTilerView.swift
//  Arvo
//
//  Created by Farid Shabonov on 17.09.2025.
//

import CoreLocation
import DesignSystem
import MapTilerSDK
import SwiftUI

// MARK: - Enhanced MapTilesView with MapTiler SDK Features
struct MapTilerView: View {
    @Binding var path: [PropertiesNavigation]
    @StateObject private var viewModel: MapTilerViewModel
    @State private var mapContainerKey = UUID()

    // Bottom padding constants for different contexts
    private let mainMapBottomPadding: CGFloat = 180

    init(path: Binding<[PropertiesNavigation]>, viewModel: MapTilerViewModel? = nil) {
        self._path = path
        self._viewModel = StateObject(wrappedValue: viewModel ?? MapTilerViewModel())
    }

    var body: some View {
        ZStack {
            // Main Map View
            MTMapViewContainer(
                map: viewModel.mapView, onMapReady: nil,
                onMapInitialized: {
                    // Map is ready - properties will be synced from PropertiesView
                    // Do NOT call loadProperties() here to avoid race condition with filtered properties

                    // Set up annotation tap handler
                    viewModel.onAnnotationTapped = { [weak viewModel] property in
                        guard let viewModel = viewModel else { return }
                        if viewModel.showPopupOnAnnotationTap {
                            viewModel.showPropertyPopup(for: property)
                        } else {
                            path.append(.propertyDetails(propertyCard: property))
                        }
                    }

                    // Set up zoom level monitoring
                    Task {
                        await setupZoomLevelMonitoring()
                    }
                },
                onMarkerTapped: { coordinate in
                    // Handle marker tap - check for polygon area first, then property
                    Task {
                        // First check for polygon area tap
                        if let areaId = await MapTilerManager.shared.findPolygonAreaAtCoordinate(coordinate),
                           let area = viewModel.polygonAreas.first(where: { $0.id == areaId }) {
                            viewModel.showPolygonAreaPopup(for: area)
                            return
                        }
                        
                        // Then check for property tap (existing logic)
                        if let property = await viewModel.findClosestProperty(to: coordinate) {
                            if viewModel.showPopupOnAnnotationTap {
                                viewModel.showPropertyPopup(for: property)
                            } else {
                                path.append(.propertyDetails(propertyCard: property))
                            }
                        }
                    }
                }
            )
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
                    // Property Count - only show when properties are loaded
                    if viewModel.properties.count > 0 {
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
                    }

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

            // Property Detail Popup Overlay
            if viewModel.isPopupPresented, let property = viewModel.selectedPropertyForPopup {
                ZStack {
                    // Semi-transparent background that dismisses on tap
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                        .onTapGesture {
                            viewModel.dismissPropertyPopup()
                        }

                    // Popup content
                    VStack {
                        Spacer()

                        MapPropertyDetailPopup(
                            model: property.toMapPropertyDetailPopupModel(),
                            bottomPadding: mainMapBottomPadding,
                            onViewDetails: {
                                // Dismiss popup and navigate to property details
                                let selectedProperty = property
                                viewModel.dismissPropertyPopup()

                                // Small delay to ensure popup dismisses before navigation
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                    path.append(.propertyDetails(propertyCard: selectedProperty))
                                }
                            }
                        )
                        .padding(.horizontal, 20)
                        .padding(.bottom, mainMapBottomPadding)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .animation(
                    .spring(response: 0.3, dampingFraction: 0.8), value: viewModel.isPopupPresented)
            }
            
            // Polygon Area Popup Overlay
            if viewModel.isPolygonAreaPopupPresented, let area = viewModel.selectedPolygonAreaForPopup {
                ZStack {
                    // Semi-transparent background that dismisses on tap
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                        .onTapGesture {
                            viewModel.dismissPolygonAreaPopup()
                        }
                    
                    // Popup content
                    VStack {
                        Spacer()
                        
                        MapPropertyDetailPopup(
                            model: area.toMapPropertyDetailPopupModel(),
                            bottomPadding: mainMapBottomPadding,
                            showViewPropertyButton: false,
                            onViewDetails: {}
                        )
                        .padding(.horizontal, 20)
                        .padding(.bottom, mainMapBottomPadding)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .animation(
                    .spring(response: 0.3, dampingFraction: 0.8), value: viewModel.isPolygonAreaPopupPresented)
            }
        }
        .onAppear {
            // Force refresh the map container when view appears
            // This ensures the map is re-added to the view hierarchy after coming back from detail view
            mapContainerKey = UUID()

            // Refresh viewed status for all annotations when returning to map
            // This ensures the "Viewed" badge appears on properties that were viewed
            viewModel.refreshAnnotationViewedStatus()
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
    MapTilerView(path: .constant([]), viewModel: MapTilerViewModel())
}
