//
//  PolygonAreaService.swift
//  Arvo
//
//  Created on 2025-01-XX.
//

import Foundation

// MARK: - Polygon Area Service Protocol
protocol PolygonAreaServiceProtocol {
    func fetchPolygonAreas() async throws -> [PolygonAreaModel]
}

// MARK: - Polygon Area Service Implementation
@MainActor
class PolygonAreaService: PolygonAreaServiceProtocol {
    static let shared = PolygonAreaService()
    
    // Flag to switch between mock data and API
    // Set to false when API is ready
    private var useMockData: Bool = true
    
    private init() {}
    
    /// Fetch polygon areas from API or return mock data
    /// - Returns: Array of PolygonAreaModel
    /// - Throws: Error if API call fails (when useMockData is false)
    func fetchPolygonAreas() async throws -> [PolygonAreaModel] {
        if useMockData {
            return mockPolygonAreas()
        } else {
            return try await fetchPolygonAreasFromAPI()
        }
    }
    
    // MARK: - Mock Data
    
    /// Returns hardcoded mock polygon areas matching the provided JSON example
    private func mockPolygonAreas() -> [PolygonAreaModel] {
        return [
            PolygonAreaModel(
                id: "5ccb953c-8d75-4439-b4f6-d4c32da5d816",
                title: "Palm Jumeirah Area",
                rewards: PolygonAreaRewards(
                    currencyValueThreshold: 1,
                    pointsGainedAmount: 2
                ),
                expFiveYearReturn: 0.49,
                avgRentalReturn: 0.3843,
                tags: [
                    PolygonAreaTag(
                        title: "Tourism Destination",
                        iconSvg: "https://pkvkyfrlohttdebicbfl.supabase.co/storage/v1/object/public/property-badge-icon/b2accd73-420f-4ecb-8ce6-a4ae05b6b0df/00aaa2c8-1743-4aa4-852e-5b3370e5b507_1763634579060.svg"
                    ),
                    PolygonAreaTag(
                        title: "Beachfront",
                        iconSvg: "https://pkvkyfrlohttdebicbfl.supabase.co/storage/v1/object/public/property-badge-icon/b2accd73-420f-4ecb-8ce6-a4ae05b6b0df/00aaa2c8-1743-4aa4-852e-5b3370e5b507_1763634579060.svg"
                    ),
                    PolygonAreaTag(
                        title: "68 Minutes from Airport",
                        iconSvg: "https://pkvkyfrlohttdebicbfl.supabase.co/storage/v1/object/public/property-badge-icon/b2accd73-420f-4ecb-8ce6-a4ae05b6b0df/00aaa2c8-1743-4aa4-852e-5b3370e5b507_1763634579060.svg"
                    )
                ],
                coordinates: [
                    [55.14872693326333, 25.102213974405913],
                    [55.151963217673426, 25.103953014320155],
                    [55.15288787036184, 25.107205596666105],
                    [55.14029836837253, 25.115256170924184],
                    [55.13670644831262, 25.111263152356585],
                    [55.13663532118264, 25.11129535464096],
                    [55.14872693326333, 25.102213974405913]
                ]
            ),
            PolygonAreaModel(
                id: "5ccb953c-8d75-4439-b4aa-d4c32da5d816",
                title: "Circle Area",
                rewards: PolygonAreaRewards(
                    currencyValueThreshold: 2,
                    pointsGainedAmount: 3
                ),
                expFiveYearReturn: 0.29,
                avgRentalReturn: 0.2843,
                tags: [
                    PolygonAreaTag(
                        title: "Tourism Destination",
                        iconSvg: "https://pkvkyfrlohttdebicbfl.supabase.co/storage/v1/object/public/property-badge-icon/b2accd73-420f-4ecb-8ce6-a4ae05b6b0df/00aaa2c8-1743-4aa4-852e-5b3370e5b507_1763634579060.svg"
                    ),
                    PolygonAreaTag(
                        title: "Beachfront",
                        iconSvg: "https://pkvkyfrlohttdebicbfl.supabase.co/storage/v1/object/public/property-badge-icon/b2accd73-420f-4ecb-8ce6-a4ae05b6b0df/00aaa2c8-1743-4aa4-852e-5b3370e5b507_1763634579060.svg"
                    ),
                    PolygonAreaTag(
                        title: "68 Minutes from Airport",
                        iconSvg: "https://pkvkyfrlohttdebicbfl.supabase.co/storage/v1/object/public/property-badge-icon/b2accd73-420f-4ecb-8ce6-a4ae05b6b0df/00aaa2c8-1743-4aa4-852e-5b3370e5b507_1763634579060.svg"
                    )
                ],
                coordinates: [
                    [55.19955272157455, 25.045820248173342],
                    [55.20397264434831, 25.044630841811994],
                    [55.21049312447775, 25.046375300526904],
                    [55.22020820225717, 25.05152923809814],
                    [55.22147728899401, 25.056286526609412],
                    [55.2182389297337, 25.06734650859994],
                    [55.214077769034134, 25.073058806718663],
                    [55.21110197944529, 25.07488213537418],
                    [55.20891389886347, 25.07416866217679],
                    [55.20103680877392, 25.064932772874158],
                    [55.1979734959603, 25.061880416017942],
                    [55.19648560116656, 25.058352272443628],
                    [55.19587293860329, 25.055537613154613],
                    [55.196162931912, 25.051452255753603],
                    [55.19703291182449, 25.04856237839475],
                    [55.19941085692187, 25.045724977986453],
                    [55.19955272157455, 25.045820248173342]
                ]
            )
        ]
    }
    
    // MARK: - API Implementation
    
    /// Fetch polygon areas from the API
    /// This method will be implemented when API is ready
    private func fetchPolygonAreasFromAPI() async throws -> [PolygonAreaModel] {
        // TODO: Implement API call similar to PropertiesService.fetchPropertiesListV2()
        // Endpoint: /functions/v1/polygon-areas
        // Use EdgeFunctionsService.prepareHeaders(includeAuthToken: true)
        // Decode PolygonAreaAPIResponse
        // Return response.data
        
        // Placeholder implementation
        throw NSError(domain: "PolygonAreaService", code: -1, userInfo: [NSLocalizedDescriptionKey: "API not implemented yet"])
    }
}

