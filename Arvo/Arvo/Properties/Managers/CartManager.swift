//
//  CartManager.swift
//  Arvo
//
//  Created by Farid Shabonov on 20.01.2025.
//

import Foundation
import Combine
import DesignSystem

@MainActor
class CartManager: ObservableObject {
    static let shared = CartManager()
    
    @Published var items: [CartItem] = []
    
    private init() {}
    
    var totalInvestment: Double {
        items.reduce(0) { $0 + $1.investmentAmount }
    }
    
    var itemCount: Int {
        items.count
    }
    
    func calculateAnnualIncome(investmentAmount: Double, annualYield: Double) -> Double {
        return investmentAmount * (annualYield / 100.0)
    }
    
    func calculateBricksPoints(investmentAmount: Double) -> Int {
        // Example: 1 point per 100 AED invested
        // Adjust this formula based on actual business rules
        return Int(investmentAmount / 100.0)
    }
    
    func addItem(
        propertyId: UUID,
        propertyName: String,
        propertyImageURL: String?,
        propertyImageName: String?,
        investmentAmount: Double,
        annualYield: Double,
        investmentStrategy: InvestmentStrategy
    ) {
        let annualIncome = calculateAnnualIncome(investmentAmount: investmentAmount, annualYield: annualYield)
        let bricksPoints = calculateBricksPoints(investmentAmount: investmentAmount)
        
        let newItem = CartItem(
            propertyId: propertyId,
            propertyName: propertyName,
            propertyImageURL: propertyImageURL,
            propertyImageName: propertyImageName,
            investmentAmount: investmentAmount,
            annualIncome: annualIncome,
            bricksPoints: bricksPoints,
            investmentStrategy: investmentStrategy,
            annualYield: annualYield
        )
        
        // Check if property already exists in cart
        if let existingIndex = items.firstIndex(where: { $0.propertyId == propertyId }) {
            // Update existing item by adding to investment amount
            var existing = items[existingIndex]
            let updatedAmount = existing.investmentAmount + investmentAmount
            let updatedAnnualIncome = calculateAnnualIncome(investmentAmount: updatedAmount, annualYield: existing.annualYield)
            let updatedBricksPoints = calculateBricksPoints(investmentAmount: updatedAmount)
            
            let updatedItem = CartItem(
                propertyId: existing.propertyId,
                propertyName: existing.propertyName,
                propertyImageURL: existing.propertyImageURL,
                propertyImageName: existing.propertyImageName,
                investmentAmount: updatedAmount,
                annualIncome: updatedAnnualIncome,
                bricksPoints: updatedBricksPoints,
                investmentStrategy: existing.investmentStrategy,
                annualYield: existing.annualYield
            )
            items[existingIndex] = updatedItem
        } else {
            items.append(newItem)
        }
    }
    
    func removeItem(_ item: CartItem) {
        items.removeAll { $0.id == item.id }
    }
    
    func removeItem(byPropertyId propertyId: UUID) {
        items.removeAll { $0.propertyId == propertyId }
    }
    
    func updateInvestmentAmount(for itemId: UUID, newAmount: Double) {
        guard let index = items.firstIndex(where: { $0.id == itemId }) else { return }
        var item = items[index]
        
        // Recalculate based on new amount
        let newAnnualIncome = calculateAnnualIncome(investmentAmount: newAmount, annualYield: item.annualYield)
        let newBricksPoints = calculateBricksPoints(investmentAmount: newAmount)
        
        item = CartItem(
            propertyId: item.propertyId,
            propertyName: item.propertyName,
            propertyImageURL: item.propertyImageURL,
            propertyImageName: item.propertyImageName,
            investmentAmount: newAmount,
            annualIncome: newAnnualIncome,
            bricksPoints: newBricksPoints,
            investmentStrategy: item.investmentStrategy,
            annualYield: item.annualYield
        )
        items[index] = item
    }
    
    func clearCart() {
        items.removeAll()
    }
    
    func isPropertyInCart(propertyId: UUID) -> Bool {
        items.contains { $0.propertyId == propertyId }
    }

    #if DEBUG
    /// Seeds the cart with sample investments so the checkout flow can be
    /// exercised without going through property browse + add-to-cart.
    /// DEBUG-only — never compiled into release builds.
    func loadMockData() {
        items = [
            CartItem(
                propertyId: UUID(),
                propertyName: "1 Bed in Canal Front Residences in Dubai Maritime City",
                propertyImageURL: nil,
                propertyImageName: nil,
                investmentAmount: 3000,
                annualIncome: calculateAnnualIncome(investmentAmount: 3000, annualYield: 8.5),
                bricksPoints: calculateBricksPoints(investmentAmount: 3000),
                investmentStrategy: .balanced,
                annualYield: 8.5
            ),
            CartItem(
                propertyId: UUID(),
                propertyName: "1 Bed in Fairways North Tower, The Greens",
                propertyImageURL: nil,
                propertyImageName: nil,
                investmentAmount: 2400,
                annualIncome: calculateAnnualIncome(investmentAmount: 2400, annualYield: 7.2),
                bricksPoints: calculateBricksPoints(investmentAmount: 2400),
                investmentStrategy: .highYield,
                annualYield: 7.2
            )
        ]
    }
    #endif
}

