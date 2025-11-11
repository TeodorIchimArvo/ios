//
//  PropertyDetailMapView.swift
//  Arvo
//
//  Created by Farid Shabonov on 19.10.2025.
//

import CoreLocation
import DesignSystem
import MapTilerSDK
import SwiftUI

// Bottom padding constant for detail map context
private let detailMapBottomPadding: CGFloat = 40

// MARK: - Property Detail Map View
/// A simple map view for showing a single property location in detail popup
/// Reuses the existing map view from the main screen with all polygons already loaded
struct PropertyDetailMapView: View {
    let propertyCard: PropertyCardModel
    let mapView: MTMapView
    let allProperties: [PropertyCardModel]
    let onClose: () -> Void
    var onAnnotationTapped: ((PropertyCardModel) -> Void)?
    var onNavigateToProperty: ((PropertyCardModel) -> Void)?

    @StateObject private var viewModel: PropertyDetailMapViewModel

    init(
        propertyCard: PropertyCardModel,
        mapView: MTMapView,
        allProperties: [PropertyCardModel] = [],
        onClose: @escaping () -> Void,
        onAnnotationTapped: ((PropertyCardModel) -> Void)? = nil,
        onNavigateToProperty: ((PropertyCardModel) -> Void)? = nil
    ) {
        self.propertyCard = propertyCard
        self.mapView = mapView
        self.allProperties = allProperties
        self.onClose = onClose
        self.onAnnotationTapped = onAnnotationTapped
        self.onNavigateToProperty = onNavigateToProperty
        self._viewModel = StateObject(
            wrappedValue: PropertyDetailMapViewModel(
                propertyCard: propertyCard,
                mapView: mapView,
                allProperties: allProperties,
                onNavigateToProperty: onNavigateToProperty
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
                    // Set up annotation tap handler to show popup
                    setupAnnotationTapHandler()
                },
                onMapInitialized: {
                    // Map is already initialized with polygons from main view
                    // Just ensure we're centered on the property
                    viewModel.flyToProperty()
                    // Set up annotation tap handler to show popup
                    setupAnnotationTapHandler()
                },
                onMarkerTapped: { coordinate in
                    // Handle polygon tap by finding the closest property and showing popup
                    Task {
                        if let property = await viewModel.findClosestProperty(to: coordinate) {
                            print(
                                "🚀 PropertyDetailMapView: Showing popup for polygon-tapped property: \(property.title)"
                            )
                            viewModel.showPropertyPopup(for: property)
                        }
                    }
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
                            bottomPadding: detailMapBottomPadding,
                            showViewPropertyButton: property.id != propertyCard.id,
                            onViewDetails: {
                                // If it's a different property, navigate to it
                                if property.id != propertyCard.id {
                                    let selectedProperty = property
                                    viewModel.dismissPropertyPopup()

                                    // Small delay to ensure popup dismisses before navigation
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                        viewModel.onNavigateToProperty?(selectedProperty)
                                    }
                                } else {
                                    // Same property, just dismiss
                                    viewModel.dismissPropertyPopup()
                                }
                            }
                        )
                        .padding(.horizontal, 20)
                        .padding(.bottom, detailMapBottomPadding)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .animation(
                    .spring(response: 0.3, dampingFraction: 0.8), value: viewModel.isPopupPresented)
            }
        }
        .overlay(alignment: .bottom) {
            // Only show "Return to Center" button when popup is not presented
            if !viewModel.isPopupPresented {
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
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onDisappear {
            // Restore original annotation tap handler when view disappears
            viewModel.restoreAnnotationTapHandler()
        }
    }

    // MARK: - Private Methods

    /// Set up annotation tap handler to show popup when annotations are tapped
    /// This redirects annotation taps to show the popup instead of navigating
    private func setupAnnotationTapHandler() {
        // Access the MapTilerViewModel that manages this mapView
        // Since PropertyDetailView uses MockMapTilerViewModel.shared, we can access it
        // Store the previous callback and set up our own
        viewModel.setupAnnotationTapHandler { property in
            // Show popup instead of navigating
            viewModel.showPropertyPopup(for: property)
        }

        // Also use the provided callback if available
        if let onAnnotationTapped = onAnnotationTapped {
            viewModel.onAnnotationTappedCallback = { property in
                viewModel.showPropertyPopup(for: property)
                onAnnotationTapped(property)
            }
        }
    }
}

// MARK: - Property Detail Map ViewModel
@MainActor
class PropertyDetailMapViewModel: ObservableObject {
    @Published var isLoading = false

    // Popup state management
    @Published var selectedPropertyForPopup: PropertyCardModel?
    @Published var isPopupPresented: Bool = false

    // Callback for annotation taps (set by PropertyDetailMapView)
    var onAnnotationTappedCallback: ((PropertyCardModel) -> Void)?

    // Store the previous annotation tap handler to restore it later
    private var previousAnnotationTapHandler: ((PropertyCardModel) -> Void)?

    private(set) var mapView: MTMapView
    private let propertyCard: PropertyCardModel
    private let allProperties: [PropertyCardModel]

    // Same default center as main map (Burj Khalifa)
    private let defaultCenter = CLLocationCoordinate2D(latitude: 25.1972, longitude: 55.2744)
    private let defaultZoom: Double = 10.0

    var onNavigateToProperty: ((PropertyCardModel) -> Void)?

    init(
        propertyCard: PropertyCardModel,
        mapView: MTMapView,
        allProperties: [PropertyCardModel] = [],
        onNavigateToProperty: ((PropertyCardModel) -> Void)? = nil
    ) {
        self.propertyCard = propertyCard
        self.mapView = mapView
        self.allProperties = allProperties
        self.onNavigateToProperty = onNavigateToProperty
    }

    // MARK: - Popup Management

    /// Show property popup for the given property
    func showPropertyPopup(for property: PropertyCardModel) {
        selectedPropertyForPopup = property
        isPopupPresented = true
    }

    /// Dismiss the property popup
    func dismissPropertyPopup() {
        isPopupPresented = false
        selectedPropertyForPopup = nil
    }

    /// Set up annotation tap handler by redirecting MapTilerViewModel's callback
    func setupAnnotationTapHandler(handler: @escaping (PropertyCardModel) -> Void) {
        // Access MockMapTilerViewModel.shared to redirect its onAnnotationTapped
        // This is a workaround since PropertyDetailMapView uses a shared mapView
        if let mockViewModel = getMapTilerViewModel() {
            // Store the previous handler
            previousAnnotationTapHandler = mockViewModel.onAnnotationTapped

            // Set up our handler
            mockViewModel.onAnnotationTapped = handler
        }
    }

    /// Restore the original annotation tap handler
    func restoreAnnotationTapHandler() {
        if let mockViewModel = getMapTilerViewModel(),
            let previousHandler = previousAnnotationTapHandler
        {
            mockViewModel.onAnnotationTapped = previousHandler
            previousAnnotationTapHandler = nil
        }
    }

    /// Get the MapTilerViewModel that manages this mapView
    /// This accesses MockMapTilerViewModel.shared since PropertyDetailView uses it
    private func getMapTilerViewModel() -> MapTilerViewModelProtocol? {
        // Access MockMapTilerViewModel.shared
        // This is a workaround - ideally we'd pass the view model reference
        return MockMapTilerViewModel.shared
    }

    /// Find the property closest to a given coordinate
    func findClosestProperty(to coordinate: CLLocationCoordinate2D) async -> PropertyCardModel? {
        // Use allProperties if available, otherwise fall back to MockMapTilerViewModel.shared.properties
        let propertiesToSearch =
            allProperties.isEmpty ? MockMapTilerViewModel.shared.properties : allProperties
        guard !propertiesToSearch.isEmpty else { return nil }

        var closestProperty: PropertyCardModel?
        var closestDistance = Double.infinity

        for property in propertiesToSearch {
            let distance = calculateDistance(from: coordinate, to: property.coordinate)
            if distance < closestDistance {
                closestDistance = distance
                closestProperty = property
            }
        }

        return closestProperty
    }

    /// Calculate distance between two coordinates
    private func calculateDistance(
        from coord1: CLLocationCoordinate2D, to coord2: CLLocationCoordinate2D
    ) -> Double {
        let latDiff = coord1.latitude - coord2.latitude
        let lonDiff = coord1.longitude - coord2.longitude
        return sqrt(latDiff * latDiff + lonDiff * lonDiff)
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

            print(
                "✅ Flew to property at: \(propertyCard.coordinate.latitude), \(propertyCard.coordinate.longitude)"
            )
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

            print(
                "✅ Returned to center (Burj Khalifa): \(defaultCenter.latitude), \(defaultCenter.longitude)"
            )
        }
    }
}
