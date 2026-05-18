//
//  WalletTrashCell.swift
//  DesignSystem
//

import SwiftUI

/// 44×44 destructive button paired with `WalletCellContainer` rows in the
/// manage screen.
public struct WalletTrashCell: View {
    private let action: () -> Void

    public init(action: @escaping () -> Void) {
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Image(systemName: "trash")
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(Color.cardOutline)
                .frame(width: 44, height: 44)
                .background(Color.cardFillMedium)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.cardOutline.opacity(0.4), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}
