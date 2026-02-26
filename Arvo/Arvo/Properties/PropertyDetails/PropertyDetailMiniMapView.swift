//
//  PropertyDetailMiniMapView.swift
//  Arvo
//
//  Created by Farid Shabonov on 22.02.2026.
//

import CoreLocation
import MapTilerSDK
import SwiftUI

// MARK: - PropertyDetailMiniMapView

/// A lightweight, non-interactive MapTiler map view intended for use as a
/// thumbnail inside the Property Overview card.
///
/// Renders the property location centered at zoom 15 using the same custom
/// MapTiler style as the full-screen property map. User interaction is
/// disabled — tapping is handled by the parent card's expand button.
struct PropertyDetailMiniMapView: View {

    // MARK: - Properties

    let coordinate: CLLocationCoordinate2D

    @StateObject private var viewModel: PropertyDetailMiniMapViewModel

    // MARK: - Initialization

    init(coordinate: CLLocationCoordinate2D) {
        self.coordinate = coordinate
        self._viewModel = StateObject(
            wrappedValue: PropertyDetailMiniMapViewModel(coordinate: coordinate)
        )
    }

    // MARK: - Body

    var body: some View {
        MTMapViewContainer(
            map: viewModel.mapView,
            onMapInitialized: nil
        )
        .allowsHitTesting(false)
    }
}

// MARK: - PropertyDetailMiniMapViewModel

@MainActor
private final class PropertyDetailMiniMapViewModel: ObservableObject {

    // MARK: - Properties

    private(set) var mapView: MTMapView

    // MARK: - Constants

    private static let customMapStyleID = "01997116-2e88-7000-9841-29e360371dbe"
    private static let miniMapZoom: Double = 15.0

    // MARK: - Initialization

    init(coordinate: CLLocationCoordinate2D) {
        let styleURL = URL(
            string: "https://api.maptiler.com/maps/\(Self.customMapStyleID)/style.json?key=\(MapTilerConfig.resolvedAPIKey)"
        )!
        self.mapView = MTMapView(
            frame: CGRect(x: 0, y: 0, width: 375, height: 240),
            options: MTMapOptions(center: coordinate, zoom: Self.miniMapZoom),
            referenceStyle: .custom(styleURL)
        )
    }
}
