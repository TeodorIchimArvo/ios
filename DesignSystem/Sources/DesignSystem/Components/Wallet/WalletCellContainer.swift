//
//  WalletCellContainer.swift
//  DesignSystem
//

import SwiftUI

/// 8pt-radius cell used throughout the wallet flows. Height is content-
/// driven: rows whose content is 24pt tall (badge / icon wrapped to 24pt)
/// land at 44pt with the 10pt vertical padding; multi-row content (amount
/// input, payment summary) grows naturally beyond that.
public struct WalletCellContainer<Content: View>: View {
    @ViewBuilder private let content: () -> Content

    public init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    public var body: some View {
        content()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.cardFillMedium)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.cardOutline.opacity(0.4), lineWidth: 1)
            )
    }
}
