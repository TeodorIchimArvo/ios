//
//  AppleMapsView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import MapKit

// MARK: - Apple Maps View
struct AppleMapsView: UIViewRepresentable {
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 25.1972, longitude: 55.2744), // Burj Khalifa
        span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
    )
    
    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        
        // Set initial region to Burj Khalifa
        mapView.setRegion(region, animated: false)
        
        // Add UAE property annotations
        addPropertyAnnotations(to: mapView)
        
        // Configure map appearance
        mapView.mapType = .standard
        mapView.showsUserLocation = false
        mapView.showsCompass = true
        mapView.showsScale = true
        
        return mapView
    }
    
    func updateUIView(_ mapView: MKMapView, context: Context) {
        // Update map if needed
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    private func addPropertyAnnotations(to mapView: MKMapView) {
        let properties = [
            PropertyAnnotation(
                coordinate: CLLocationCoordinate2D(latitude: 25.1972, longitude: 55.2744),
                title: "Burj Khalifa Residence",
                subtitle: "AED 15,000/month"
            ),
            PropertyAnnotation(
                coordinate: CLLocationCoordinate2D(latitude: 25.2048, longitude: 55.2708),
                title: "Downtown Dubai Apartment",
                subtitle: "AED 12,000/month"
            ),
            PropertyAnnotation(
                coordinate: CLLocationCoordinate2D(latitude: 25.1881, longitude: 55.2796),
                title: "Business Bay Villa",
                subtitle: "AED 18,000/month"
            ),
            PropertyAnnotation(
                coordinate: CLLocationCoordinate2D(latitude: 25.2284, longitude: 55.2603),
                title: "Marina Apartment",
                subtitle: "AED 10,000/month"
            ),
            PropertyAnnotation(
                coordinate: CLLocationCoordinate2D(latitude: 25.0657, longitude: 55.1713),
                title: "JBR Beachfront",
                subtitle: "AED 14,000/month"
            )
        ]
        
        mapView.addAnnotations(properties)
    }
    
    // MARK: - Coordinator
    class Coordinator: NSObject, MKMapViewDelegate {
        var parent: AppleMapsView
        
        init(_ parent: AppleMapsView) {
            self.parent = parent
        }
        
        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            guard let propertyAnnotation = annotation as? PropertyAnnotation else {
                return nil
            }
            
            let identifier = "PropertyAnnotation"
            var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier)
            
            if annotationView == nil {
                annotationView = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: identifier)
                annotationView?.canShowCallout = true
            } else {
                annotationView?.annotation = annotation
            }
            
            // Customize marker appearance
            if let markerView = annotationView as? MKMarkerAnnotationView {
                markerView.markerTintColor = UIColor(Color.primaryOrange)
                markerView.glyphImage = UIImage(systemName: "house.fill")
                markerView.glyphTintColor = .white
            }
            
            return annotationView
        }
        
        func mapView(_ mapView: MKMapView, regionDidChangeAnimated animated: Bool) {
            // Restrict map to UAE region
            restrictToUAERegion(mapView)
        }
        
        private func restrictToUAERegion(_ mapView: MKMapView) {
            let uaeCenter = CLLocationCoordinate2D(latitude: 24.0, longitude: 54.0)
            let maxLatitudeDelta: CLLocationDegrees = 2.0  // Approximate UAE height
            let maxLongitudeDelta: CLLocationDegrees = 5.0  // Approximate UAE width
            
            let currentRegion = mapView.region
            
            // Check if current region is within UAE bounds
            let latitudeDelta = currentRegion.span.latitudeDelta
            let longitudeDelta = currentRegion.span.longitudeDelta
            
            // If zoomed out too far or panned outside UAE, reset to UAE center
            if latitudeDelta > maxLatitudeDelta || longitudeDelta > maxLongitudeDelta {
                let restrictedRegion = MKCoordinateRegion(
                    center: uaeCenter,
                    span: MKCoordinateSpan(
                        latitudeDelta: min(latitudeDelta, maxLatitudeDelta),
                        longitudeDelta: min(longitudeDelta, maxLongitudeDelta)
                    )
                )
                mapView.setRegion(restrictedRegion, animated: true)
            }
        }
    }
}

// MARK: - Property Annotation
class PropertyAnnotation: NSObject, MKAnnotation {
    let coordinate: CLLocationCoordinate2D
    let title: String?
    let subtitle: String?
    
    init(coordinate: CLLocationCoordinate2D, title: String, subtitle: String) {
        self.coordinate = coordinate
        self.title = title
        self.subtitle = subtitle
        super.init()
    }
}
