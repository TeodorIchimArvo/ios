//
//  PropertyDetailCalculatorOverlay.swift
//  Arvo
//
//  Created by Farid Shabonov on 21.02.2026.
//

import DesignSystem
import Networking
import SwiftUI

struct PropertyDetailCalculatorOverlayView: View {
    let propertyName: String
    let property: PropertyDetailsModel?
    let propertyCard: PropertyCardModel
    @Binding var initialInvestment: Double
    @ObservedObject var cartManager: CartManager
    let onOpenCalculator: () -> Void

    @FocusState private var isInvestmentFieldFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(propertyName)
                .font(.blinkerSemiBold(size: 20))
                .foregroundStyle(Color.black)

            HStack(spacing: 12) {
                calculatorButton
                investmentTextField
                addToCartButton
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
        .onTapGesture {
            if isInvestmentFieldFocused {
                isInvestmentFieldFocused = false
            }
        }
    }

    // MARK: - Private Views

    private var calculatorButton: some View {
        Button(action: onOpenCalculator) {
            Image.calculator
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 24, height: 24)
                .foregroundStyle(Color.darkGray)
                .frame(width: 44, height: 44)
                .background(Color.gray.opacity(0.2))
                .cornerRadius(8)
        }
    }

    private var investmentTextField: some View {
        HStack(spacing: 4) {
            Image.dirhamSign
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 16, height: 16)
                .foregroundStyle(Color.darkGray)

            TextField(
                "",
                text: Binding(
                    get: {
                        if isInvestmentFieldFocused {
                            return String(format: "%.0f", initialInvestment)
                        }
                        let formatter = NumberFormatter()
                        formatter.numberStyle = .decimal
                        formatter.maximumFractionDigits = 0
                        return formatter.string(from: NSNumber(value: initialInvestment)) ?? ""
                    },
                    set: { newValue in
                        let numericString = newValue.filter { "0123456789".contains($0) }
                        if numericString.isEmpty {
                            initialInvestment = 0
                        } else if let value = Double(numericString) {
                            initialInvestment = max(0, min(value, 100_000_000))
                        }
                    }
                )
            )
            .keyboardType(.numberPad)
            .focused($isInvestmentFieldFocused)
            .font(.blinkerSemiBold(size: 16))
            .foregroundStyle(Color.darkGray)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .background(Color.white)
        .cornerRadius(8)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(
                    isInvestmentFieldFocused ? Color.primaryOrange : Color.gray.opacity(0.3),
                    lineWidth: isInvestmentFieldFocused ? 2 : 1
                )
        )
        .animation(.easeInOut(duration: 0.2), value: isInvestmentFieldFocused)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    isInvestmentFieldFocused = false
                }
            }
        }
    }

    private var addToCartButton: some View {
        Button(action: addToCart) {
            Image(systemName: "plus")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(Color.primaryOrange)
                .cornerRadius(8)
        }
    }

    // MARK: - Private Methods

    private func addToCart() {
        isInvestmentFieldFocused = false
        guard let property = property else { return }

        let imageURL = property.images.first
        let imageName = propertyCard.imageURLs.first ?? propertyCard.imageNames.first

        cartManager.addItem(
            propertyId: property.id,
            propertyName: property.name,
            propertyImageURL: imageURL,
            propertyImageName: imageName,
            investmentAmount: initialInvestment,
            annualYield: property.annualGrossYield,
            investmentStrategy: propertyCard.investmentStrategy
        )
    }
}
