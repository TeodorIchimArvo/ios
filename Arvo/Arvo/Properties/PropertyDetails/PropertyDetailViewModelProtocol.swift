//
//  PropertyDetailViewModelProtocol.swift
//  Arvo
//
//  Created by Farid Shabonov on 14.09.2025.
//

import DesignSystem
import Foundation

// MARK: - Property Detail ViewModel Protocol
protocol PropertyDetailViewModelProtocol: ObservableObject {
    // MARK: - Published Properties
    var property: PropertyDetailsModel? { get }
    var isLoading: Bool { get }
    var errorMessage: String? { get }
    var showShareSheet: Bool { get set }
    var showMapPopup: Bool { get set }
    var selectedImageIndex: Int { get set }
    var investors: [PropertyInvestor] { get }

    // MARK: - Methods
    func loadProperty(from cardModel: PropertyCardModel)
    func loadProperty(by propertyId: UUID)
    func toggleFavorite()
    func shareProperty()
}
