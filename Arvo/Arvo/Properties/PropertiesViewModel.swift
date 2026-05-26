//
//  PropertiesViewModel.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import DesignSystem
import Foundation
import Networking

// MARK: - Properties View Model

class PropertiesViewModel: PropertiesViewModelProtocol {
    // MARK: - Published Properties

    @Published var properties: [PropertyCardModel] = []
    @Published var selectedStatus: PropertyStatus = .available
    @Published var selectedStrategies: Set<InvestmentStrategy> = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    // MARK: - Computed Properties

    var filteredProperties: [PropertyCardModel] {
        properties.filter { property in
            // Filter by status
            let statusMatch: Bool = switch selectedStatus {
            case .available:
                property.fundingStatusText == "available" || property.fundingStatusText == "funding"
            case .funded:
                property.fundingStatusText == "funded"
            case .exited:
                property.fundingStatusText == "exited" || property.exitedData != nil
            case .upcoming:
                false
            }

            // Filter by investment strategy (empty set shows all)
            let strategyMatch: Bool = if selectedStrategies.isEmpty {
                true
            } else {
                selectedStrategies.contains(property.investmentStrategy)
            }

            return statusMatch && strategyMatch
        }
    }

    var strategyAvailability: [InvestmentStrategy: Bool] {
        var result: [InvestmentStrategy: Bool] = [:]
        for strategy in InvestmentStrategy.allCases {
            result[strategy] = properties.contains { property in
                guard property.investmentStrategy == strategy else { return false }
                return switch selectedStatus {
                case .available:
                    property.fundingStatusText == "available" || property.fundingStatusText == "funding"
                case .funded:
                    property.fundingStatusText == "funded"
                case .exited:
                    property.fundingStatusText == "exited" || property.exitedData != nil
                case .upcoming:
                    false
                }
            }
        }
        return result
    }

    // MARK: - Initialization

    init() {
        loadProperties()
    }

    // MARK: - Methods

    func loadProperties() {
        isLoading = true
        errorMessage = nil

        Task { [weak self] in
            guard let self else { return }
            do {
                // Use new API contract (V2) — Supabase Edge + mock merge.
                let response = try await PropertiesService.shared.fetchPropertiesListV2()

                // Convert to PropertyCardModel array. Drop rows whose id
                // fails UUID parsing so one bad row never crashes the app.
                let properties = response.data.compactMap { PropertyCardModel(from: $0) }

                // Extract viewed IDs from backend
                let viewedIds = Set(response.data.filter(\.viewed).compactMap { UUID(uuidString: $0.id) })

                // Update properties array and merge viewed status on main actor
                await MainActor.run { [weak self] in
                    guard let self else { return }
                    // Merge with ViewedPropertiesManager (backend takes precedence)
                    ViewedPropertiesManager.shared.mergeBackendViewedStatus(viewedIds)

                    self.properties = properties
                    isLoading = false
                }
                print("📦 PropertiesViewModel: edge+mock returned \(properties.count) PropertyCardModel(s)")
            } catch {
                await MainActor.run { [weak self] in
                    guard let self else { return }
                    errorMessage = error.localizedDescription
                    isLoading = false
                }
                print("⚠️ PropertiesViewModel: edge+mock load failed: \(error.localizedDescription)")
            }

            // Side-by-side fetch from the Arvo backend-core endpoint. Results
            // are appended to the existing list so mock/Edge data continues to
            // render even when backend-core is unreachable. Failures are
            // logged, never surfaced to the UI.
            await appendBackendCoreProperties()
        }
    }

    /// Fire-and-forget fetch from the Arvo backend-core `GET /properties`
    /// endpoint. Maps each item to `PropertyCardModel` via the lenient
    /// `init?(fromBackendCore:)`, drops unmappable entries, and appends the
    /// remainder onto `self.properties`. Existing mock + Edge data is never
    /// replaced — the mock policy is to display API + mock side by side.
    private func appendBackendCoreProperties() async {
        do {
            let response = try await EdgeFunctionsService.shared.listProperties(
                page: 1,
                limit: 100,
                city: "Dubai"
            )
            let raw = response.items.count
            let mapped = response.items.compactMap { PropertyCardModel(fromBackendCore: $0) }
            print(
                "📦 PropertiesViewModel: backend-core returned \(raw) raw item(s), \(mapped.count) mapped to PropertyCardModel"
            )
            guard !mapped.isEmpty else { return }
            await MainActor.run { [weak self] in
                guard let self else { return }
                // Dedup against ids already on the list (mock, Edge, or a
                // previous backend-core append) so re-triggering loadProperties
                // never duplicates backend-core cards.
                let existingIds = Set(properties.map(\.id))
                let newItems = mapped.filter { !existingIds.contains($0.id) }
                guard !newItems.isEmpty else {
                    print("📦 PropertiesViewModel: backend-core items already present, nothing to append")
                    return
                }
                let before = properties.count
                properties.append(contentsOf: newItems)
                print(
                    "📦 PropertiesViewModel: appended \(newItems.count) backend-core items; properties: \(before) → \(properties.count)"
                )
            }
        } catch {
            print("⚠️ PropertiesViewModel: backend-core list unavailable: \(error.localizedDescription)")
        }
    }

    func refreshProperties() {
        loadProperties()
    }

    func togglePropertyLike(propertyId: UUID) {
        // Handle like action
        print("Liked property: \(propertyId.uuidString)")
        // In a real implementation, this would update the property's like status via API
    }

    func selectProperty(propertyId: UUID) {
        // Handle property selection
        print("Selected property: \(propertyId.uuidString)")
        // In a real implementation, this would navigate to property details
    }
}
