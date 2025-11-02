//
//  PropertiesView.swift
//  Arvo
//
//  Created by Farid Shabonov on 05.09.2025.
//

import DesignSystem
import GoogleMaps
import SwiftUI

struct PropertiesView: View {
    @Binding var path: [PropertiesNavigation]
    @Binding var generalSelectedTab: AppTab
    @StateObject private var featureFlags = FeatureFlags.shared
    @StateObject private var viewModel: PropertiesViewModelMocked
    @StateObject private var verificationBannerManager = VerificationBannerManager.shared
    @State private var isBottomSheetExpanded: Bool = false

    init(path: Binding<[PropertiesNavigation]>, generalSelectedTab: Binding<AppTab>) {
        self._path = path
        self._generalSelectedTab = generalSelectedTab
        self._viewModel = StateObject(wrappedValue: PropertiesViewModelMocked())
    }

    var body: some View {
        NavigationStack(path: $path) {
            ZStack {
                // Background Map View
                mapBackgroundView

                // Bottom Sheet
                ScrollableBottomSheet(
                    isExpanded: $isBottomSheetExpanded,
                    collapsedHeight: 180,
                    expandedHeight: 0.8
                ) {
                    VStack(spacing: 0) {
                        // Filter Tabs
                        filterTabsView

                        // Investment Strategy Filter Chips
                        filterChipsView

                        // Properties List
                        propertiesListContent
                    }
                    .padding(.horizontal, 16)
                }
                
                // Verification Banner (appears above bottom sheet)
                VStack {
                    Spacer()
                    
                    VerificationBannerView(
                        isVisible: $verificationBannerManager.shouldShowBanner,
                        onGetVerifiedTapped: {
                            verificationBannerManager.startVerification()
                        }
                    )
                }
                .ignoresSafeArea(.keyboard)
            }
            .navigationDestination(for: PropertiesNavigation.self) { destination in
                switch destination {
                case .propertyDetails(let propertyCard):
                    PropertyDetailView(
                        propertyCard: propertyCard,
                        sharedMapView: MockMapTilerViewModel.shared.mapView,
                        generalSelectedTab: $generalSelectedTab
                    )
                }
            }
            .onAppear {
                viewModel.loadProperties()
                // Check verification status when view appears
                Task {
                    await verificationBannerManager.checkVerificationStatus()
                }
            }
        }
    }

    // MARK: - Background Map View
    private var mapBackgroundView: some View {
        Group {
            switch featureFlags.selectedMapProvider {
            case .googleMaps:
                PropertiesMapView()
            case .appleMaps:
                AppleMapsView()
            case .mapTiles:
                MapTilerView(path: $path, viewModel: MockMapTilerViewModel.shared)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea(.all, edges: .top)
    }

    // MARK: - Filter Tabs View
    private var filterTabsView: some View {
        ZStack {
            // Main content with buttons
            HStack(alignment: .center, spacing: 0) {
                ForEach(PropertyStatus.allCases, id: \.self) { status in
                    Button(action: {
                        viewModel.selectedStatus = status
                    }) {
                        Text(status.rawValue)
                            .font(.system(size: 16, weight: .medium))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(
                                viewModel.selectedStatus == status
                                    ? Color.primaryOrange : Color.darkGray
                            )
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.plain)
                }
            }
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.filterLightGray, lineWidth: 1)
            )
            .cornerRadius(20)

            // Overlay separators positioned exactly between buttons
            GeometryReader { geometry in
                let buttonWidth = geometry.size.width / CGFloat(PropertyStatus.allCases.count)

                HStack(spacing: 0) {
                    ForEach(Array(PropertyStatus.allCases.enumerated()), id: \.element) {
                        index, status in
                        if index < PropertyStatus.allCases.count - 1 {
                            Spacer()
                                .frame(width: buttonWidth)

                            Rectangle()
                                .fill(Color.filterLightGray)
                                .frame(width: 1)
                                .frame(height: geometry.size.height * 0.67)
                        }
                    }
                }
            }
        }
        .padding(.bottom, 16)
    }

    // MARK: - Filter Chips View
    private var filterChipsView: some View {
        HStack(alignment: .center, spacing: 8) {
            ForEach(InvestmentStrategy.allCases, id: \.self) { strategy in
                PrimaryButton(
                    title: strategy.rawValue,
                    style: .secondary,
                    state: viewModel.selectedStrategy == strategy ? .pressed : .normal,
                    iconName: strategy.iconName,
                    fontSize: 12,
                    borderMode: .rounded,
                    action: {
                        viewModel.selectedStrategy = strategy
                    }
                )
                .frame(minWidth: 0, maxWidth: .infinity)
                .fixedSize(horizontal: true, vertical: false)
            }
        }
        .padding(.bottom, 20)
    }

    // MARK: - Properties List Content
    private var propertiesListContent: some View {
        LazyVStack(spacing: 16) {
            ForEach(viewModel.filteredProperties, id: \.id) { property in
                PropertyCard(
                    model: property,
                    action: PropertyCardAction(
                        onCardTapped: {
                            viewModel.selectProperty(propertyId: property.id)
                            path.append(.propertyDetails(propertyCard: property))
                        },
                        onLikeTapped: {
                            viewModel.togglePropertyLike(propertyId: property.id)
                        }
                    )
                )
            }
        }
        .padding(.bottom, 80)
    }
}

// MARK: - Properties Map View
struct PropertiesMapView: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        // Check if Google Maps is properly initialized
        if GoogleMapsConfig.apiKey != "YOUR_API_KEY_HERE" {
            return createMapView()
        } else {
            return createPlaceholderView()
        }
    }

    private func createMapView() -> GMSMapView {
        // Initialize Google Maps centered on Burj Khalifa, Dubai
        let camera = GMSCameraPosition.camera(
            withLatitude: 25.1972,  // Burj Khalifa latitude
            longitude: 55.2744,  // Burj Khalifa longitude
            zoom: 11.0
        )
        let mapView = GMSMapView.map(withFrame: CGRect.zero, camera: camera)

        // Restrict map to UAE region
        setupMapRestrictions(mapView)

        // Add sample property markers in UAE
        addPropertyMarkers(to: mapView)

        return mapView
    }

    private func createPlaceholderView() -> UIView {
        let placeholderView = UIView()
        placeholderView.backgroundColor = Color.filterLightGray.uiColor

        let label = UILabel()
        label.text =
            "🗺️ Map View\n\nGoogle Maps API key required\n\nPlease add your API key to\nGoogleMapsConfig.swift"
        label.textAlignment = .center
        label.numberOfLines = 0
        label.textColor = Color.darkGray.uiColor
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)

        placeholderView.addSubview(label)
        label.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: placeholderView.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: placeholderView.centerYAnchor),
            label.leadingAnchor.constraint(
                greaterThanOrEqualTo: placeholderView.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(
                lessThanOrEqualTo: placeholderView.trailingAnchor, constant: -20),
        ])

        return placeholderView
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        // Update view if needed
    }

    private func setupMapRestrictions(_ mapView: GMSMapView) {
        // Define UAE boundaries (approximate bounding box)
        let uaeBounds = GMSCoordinateBounds(
            coordinate: CLLocationCoordinate2D(latitude: 22.5, longitude: 51.0),  // Southwest corner
            coordinate: CLLocationCoordinate2D(latitude: 26.0, longitude: 56.4)  // Northeast corner
        )

        // Restrict camera to UAE region
        mapView.cameraTargetBounds = uaeBounds

        // Set minimum zoom level to prevent zooming out too far
        mapView.setMinZoom(8.0, maxZoom: 18.0)
    }

    private func addPropertyMarkers(to mapView: GMSMapView) {
        let properties = [
            (
                lat: 25.1972, lng: 55.2744, title: "1BR Apartment, Tower A", price: "AED 1,168,000",
                strategy: "capitalAppreciation"
            ),
            (
                lat: 25.2048, lng: 55.2708, title: "1BR Apartment, Tower B", price: "AED 2,000,000",
                strategy: "balanced"
            ),
            (
                lat: 25.1881, lng: 55.2796, title: "1BR Apartment, Tower C", price: "AED 1,00,000",
                strategy: "highYield"
            ),
        ]

        for property in properties {
            let marker = GMSMarker()
            marker.position = CLLocationCoordinate2D(
                latitude: property.lat, longitude: property.lng)
            marker.title = property.title
            marker.snippet = property.price

            // Custom marker icon based on investment strategy
            let markerColor: UIColor
            switch property.strategy {
            case "capitalAppreciation":
                markerColor = UIColor(Color.filterGreen)
            case "balanced":
                markerColor = UIColor(Color.filterBrown)
            case "highYield":
                markerColor = UIColor(Color.filterTeal)
            default:
                markerColor = UIColor(Color.primaryOrange)
            }

            // Create custom marker icon
            let markerView = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
            markerView.backgroundColor = markerColor
            markerView.layer.cornerRadius = 10
            markerView.layer.borderWidth = 2
            markerView.layer.borderColor = UIColor.white.cgColor

            // Convert view to image
            let renderer = UIGraphicsImageRenderer(size: markerView.bounds.size)
            let markerImage = renderer.image { _ in
                markerView.drawHierarchy(in: markerView.bounds, afterScreenUpdates: true)
            }

            marker.icon = markerImage
            marker.map = mapView
        }
    }
}
