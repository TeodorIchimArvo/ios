//
//  PropertiesViewModelProtocol.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import Foundation
import DesignSystem

// MARK: - Properties ViewModel Protocol
protocol PropertiesViewModelProtocol: ObservableObject {
    // MARK: - Published Properties
    var properties: [PropertyCardModel] { get }
    var selectedStatus: PropertyStatus { get set }
    var selectedStrategies: Set<InvestmentStrategy> { get set }
    var isLoading: Bool { get }
    var errorMessage: String? { get }

    // MARK: - Computed Properties
    var filteredProperties: [PropertyCardModel] { get }
    var strategyAvailability: [InvestmentStrategy: Bool] { get }

    // MARK: - Methods
    func loadProperties()
    func refreshProperties()
    func togglePropertyLike(propertyId: UUID)
    func selectProperty(propertyId: UUID)
}

// MARK: - Property Status Enum
enum PropertyStatus: String, CaseIterable {
    case available = "Available"
    case funded = "Funded"
    case exited = "Exited"
    case upcoming = "Upcoming"
}
