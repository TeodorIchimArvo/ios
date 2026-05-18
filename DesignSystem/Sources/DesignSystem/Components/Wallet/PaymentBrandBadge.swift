//
//  PaymentBrandBadge.swift
//  DesignSystem
//

import SwiftUI

/// 28×24 bordered tile that hosts a payment brand mark (Apple Pay, Visa,
/// Mastercard, etc.) in a payment-method row.
public struct PaymentBrandBadge: View {
    private let image: Image

    public init(_ image: Image) {
        self.image = image
    }

    public var body: some View {
        image
            .resizable()
            .scaledToFit()
            .padding(.horizontal, 4)
            .padding(.vertical, 2)
            .frame(width: 28, height: 24)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 4))
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.sand8, lineWidth: 1)
            )
    }
}
