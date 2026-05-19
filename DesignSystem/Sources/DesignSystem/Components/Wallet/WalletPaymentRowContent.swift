//
//  WalletPaymentRowContent.swift
//  DesignSystem
//

import SwiftUI

/// Inner layout shared by every saved-card / saved-bank / wire / Apple-Pay
/// row in the wallet. Caller wraps this in `WalletCellContainer` (or a
/// `Button { … } label: { WalletCellContainer { WalletPaymentRowContent(…) } }`
/// to make the cell tappable).
public struct WalletPaymentRowContent: View {
    private let icon: Image?
    private let title: String
    private let trailing: String?
    private let titleColor: Color

    public init(
        icon: Image? = nil,
        title: String,
        trailing: String? = nil,
        titleColor: Color = .textDarkBrown
    ) {
        self.icon = icon
        self.title = title
        self.trailing = trailing
        self.titleColor = titleColor
    }

    public var body: some View {
        HStack(spacing: 12) {
            if let icon {
                icon
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.sand7)
                    .frame(width: 24, height: 24)
            }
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
        .frame(minHeight: 24)
    }
}
