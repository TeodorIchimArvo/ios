//
//  PropertyInvestmentResponse.swift
//  Networking
//
//  Created by Farid Shabonov on 15.01.2025.
//

import Foundation

// MARK: - Property Investment Response
/// Response model for property investment endpoint
/// Used to display investment data for properties with funded_closed status
public struct PropertyInvestmentResponse: Codable {
    /// Whether the logged-in user has investments in this property
    public let hasInvestments: Bool
    
    /// User's investment amount (only present if hasInvestments is true)
    public let userInvestmentAmount: Double?
    
    /// Total rent earned for the property
    public let totalRentEarned: Double
    
    /// Total value growth for the property
    public let totalValueGrowth: Double
    
    /// Rent earned total (for mobile display)
    public let rentEarnedTotal: Double?
    
    /// Net rental return percentage (for desktop display)
    public let netRentalReturn: Double?
    
    /// User's share breakdown (only present if hasInvestments is true)
    public let yourShare: YourShareData?
    
    // MARK: - Initialization

    public init(
        hasInvestments: Bool,
        userInvestmentAmount: Double?,
        totalRentEarned: Double,
        totalValueGrowth: Double,
        rentEarnedTotal: Double?,
        netRentalReturn: Double?,
        yourShare: YourShareData?
    ) {
        self.hasInvestments = hasInvestments
        self.userInvestmentAmount = userInvestmentAmount
        self.totalRentEarned = totalRentEarned
        self.totalValueGrowth = totalValueGrowth
        self.rentEarnedTotal = rentEarnedTotal
        self.netRentalReturn = netRentalReturn
        self.yourShare = yourShare
    }

    enum CodingKeys: String, CodingKey {
        case hasInvestments
        case userInvestmentAmount
        case totalRentEarned
        case totalValueGrowth
        case rentEarnedTotal
        case netRentalReturn
        case yourShare
    }
}

// MARK: - Your Share Data
/// User's share of investment returns
public struct YourShareData: Codable {
    /// User's share of rent earned
    public let rentEarned: Double
    
    /// User's share of value growth
    public let valueGrowth: Double
    
    /// User's share of net rental return percentage
    public let netRentalReturn: Double?
    
    // MARK: - Initialization

    public init(
        rentEarned: Double,
        valueGrowth: Double,
        netRentalReturn: Double?
    ) {
        self.rentEarned = rentEarned
        self.valueGrowth = valueGrowth
        self.netRentalReturn = netRentalReturn
    }

    enum CodingKeys: String, CodingKey {
        case rentEarned
        case valueGrowth
        case netRentalReturn
    }
}

