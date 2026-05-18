//
//  WalletSectionHeader.swift
//  DesignSystem
//

import SwiftUI

/// Uppercase section label used above grouped cells in wallet flows.
public struct WalletSectionHeader: View {
    private let title: String

    public init(_ title: String) {
        self.title = title
    }

    public var body: some View {
        Text(title.uppercased())
            .font(.blinkerSemiBold(size: 14))
            .foregroundColor(Color(hex: "#827B77"))
    }
}
