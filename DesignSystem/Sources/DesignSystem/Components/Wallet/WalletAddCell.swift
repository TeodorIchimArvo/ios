//
//  WalletAddCell.swift
//  DesignSystem
//

import SwiftUI

/// "+ Add A Bank" / "+ Add A Debit Card" pill button. 36pt height, brighter
/// stroke than `WalletCellContainer` to read as an action affordance rather
/// than a static row.
public struct WalletAddCell: View {
    private let title: String
    private let action: () -> Void

    public init(title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .semibold))
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundColor(Color(hex: "#131313"))
            .frame(maxWidth: .infinity)
            .frame(height: 36)
            .padding(.horizontal, 16)
            .background(Color.cardFillMedium)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.cardOutlineBright, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
