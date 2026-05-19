//
//  WalletBrandedRowContent.swift
//  DesignSystem
//

import SwiftUI

/// Inner layout for payment-method rows that lead with a `PaymentBrandBadge`
/// (Apple Pay, saved Visa/Mastercard). Sibling of `WalletPaymentRowContent`,
/// which leads with a plain template icon (banks / wire transfer).
public struct WalletBrandedRowContent: View {
    private let badge: Image
    private let title: String
    private let trailing: String?
    private let titleColor: Color

    public init(
        badge: Image,
        title: String,
        trailing: String? = nil,
        titleColor: Color = .textDarkBrown
    ) {
        self.badge = badge
        self.title = title
        self.trailing = trailing
        self.titleColor = titleColor
    }

    public var body: some View {
        HStack(spacing: 12) {
            PaymentBrandBadge(badge)
            Text(title)
                .font(.blinkerSemiBold(size: 16))
                .foregroundColor(titleColor)
            Spacer()
            if let trailing {
                Text(trailing)
                    .font(.blinker(size: 14))
                    .foregroundColor(Color.textDarkBrown)
            }
        }
    }
}
