//
//  MTMapViewContainer.swift
//  Arvo
//
//  Created by Farid Shabonov on 24.09.2025.
//

import SwiftUI
import MapKit
import MapTilerSDK

// MARK: - MTMapViewContainer for SwiftUI
struct MTMapViewContainer: UIViewRepresentable {
    let mapView: MTMapView
    let onMapReady: (() -> Void)?
    let onMapInitialized: (() -> Void)?
    let onMarkerTapped: ((CLLocationCoordinate2D) -> Void)?
    
    init(map: MTMapView, onMapReady: (() -> Void)? = nil, onMapInitialized: (() -> Void)? = nil, onMarkerTapped: ((CLLocationCoordinate2D) -> Void)? = nil) {
        self.mapView = map
        self.onMapReady = onMapReady
        self.onMapInitialized = onMapInitialized
        self.onMarkerTapped = onMarkerTapped
    }
    
    func makeUIView(context: Context) -> MTMapView {
        // Ensure the map view has a proper frame
        mapView.frame = CGRect(x: 0, y: 0, width: 375, height: 400) // Default size
        mapView.delegate = context.coordinator
        mapView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        
        print("🗺️ MTMapViewContainer: Created map view with frame: \(mapView.frame)")
        
        // Notify that map is ready
        DispatchQueue.main.async {
            print("🗺️ MTMapViewContainer: Notifying map is ready")
            onMapReady?()
        }
        
        return mapView
    }
    
    func updateUIView(_ uiView: MTMapView, context: Context) {
        // Ensure the frame is valid when updating
        guard uiView.frame.width <= 0 || uiView.frame.height <= 0 else { return }
        uiView.frame = CGRect(x: 0, y: 0, width: 375, height: 400)
        print("🗺️ MTMapViewContainer: Fixed invalid frame: \(uiView.frame)")
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onMapInitialized: onMapInitialized, onMarkerTapped: onMarkerTapped)
    }
    
    class Coordinator: NSObject, MTMapViewDelegate {
        let onMapInitialized: (() -> Void)?
        let onMarkerTapped: ((CLLocationCoordinate2D) -> Void)?
        
        init(onMapInitialized: (() -> Void)?, onMarkerTapped: ((CLLocationCoordinate2D) -> Void)?) {
            self.onMapInitialized = onMapInitialized
            self.onMarkerTapped = onMarkerTapped
        }
        
        func mapViewDidInitialize(_ mapView: MTMapView) {
            // Map is ready, load properties and markers
            DispatchQueue.main.async { [weak self] in
                self?.onMapInitialized?()
            }
        }
        
        func mapView(_ mapView: MTMapView, didTriggerEvent event: MTEvent, with data: MTData?) {
            // Handle map events if needed
            guard event == .didTap, let coordinate = data?.coordinate else { return }
            DispatchQueue.main.async { [weak self] in
                self?.onMarkerTapped?(coordinate)
            }
        }
    }
}
