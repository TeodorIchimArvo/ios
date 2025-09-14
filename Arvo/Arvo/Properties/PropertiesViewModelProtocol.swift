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
    var selectedStrategy: InvestmentStrategy { get set }
    var isLoading: Bool { get }
    var errorMessage: String? { get }
    
    // MARK: - Computed Properties
    var filteredProperties: [PropertyCardModel] { get }
    
    // MARK: - Methods
    func loadProperties()
    func refreshProperties()
    func togglePropertyLike(propertyId: String)
    func selectProperty(propertyId: String)
}

// MARK: - Property Status Enum
enum PropertyStatus: String, CaseIterable {
    case available = "Available"
    case funded = "Funded"
    case exited = "Exited"
}
