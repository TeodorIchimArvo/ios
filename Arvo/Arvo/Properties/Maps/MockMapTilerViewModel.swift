//
//  MockMapTilerViewModel.swift
//  Arvo
//
//  Created by Farid Shabonov on 24.09.2025.
//
//  NOTE: This mock is for PREVIEWS and TESTS only. Do not use at runtime.

#if DEBUG
    import MapTilerSDK
    import CoreLocation
    import DesignSystem

    // MARK: - Mock ViewModel for Testing and Previews Only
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
                PropertyCardModel.mockedFifthProperty,
            ]

            print("🚀 Mock: Loaded \(properties.count) properties")

            // Initialize cluster manager with data source (same as parent)
            self.dataSource = DefaultPropertyDataSource(properties: properties)
            if let dataSource = self.dataSource {
                self.clusterManager = ClusterManager(mapView: self.mapView, dataSource: dataSource)

                // Wire up property tap to call the viewModel's callback (which will be set by the view)
                self.clusterManager?.onPropertyTapped = { [weak self] property in
                    print(
                        "🔗 Mock: ClusterManager.onPropertyTapped triggered, forwarding to viewModel.onAnnotationTapped"
                    )
                    self?.onAnnotationTapped?(property)
                }

                self.clusterManager?.onClusterTapped = { [weak self] cluster in
                    print("Mock: Cluster tapped with \(cluster.count) properties")
                }
                print("🚀 Mock: ClusterManager initialized successfully")
            }

            isLoading = false

            // Add markers after cluster manager is initialized
            addMarkers()
            Task {
                await MapTilerManager.shared.addBuildingPolygonsToMap(self.mapView)
            }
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

        override func findClosestProperty(to coordinate: CLLocationCoordinate2D) async
            -> PropertyCardModel?
        {
            // Mock implementation - delegate to parent
            return await super.findClosestProperty(to: coordinate)
        }
    }
#endif
