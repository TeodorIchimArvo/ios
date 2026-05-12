//
//  WalletToast.swift
//  Arvo
//
//  Bottom-anchored success toast used by the wallet flow (e.g. after a bank
//  is saved). Auto-dismissed by the caller via a Task that clears the
//  binding.
//

import DesignSystem
import SwiftUI

struct WalletToast: View {
    let title: String
    let message: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
                .padding(8)
                .background(Color(hex: "#3FA64A"))
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.sand2)
                Text(message)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundColor(.sand2)
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color.white)
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.mortar3, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.08), radius: 12, x: 0, y: 4)
        .padding(.horizontal, 12)
        .padding(.bottom, 12)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}

#Preview {
    VStack {
        Spacer()
        WalletToast(title: "Success", message: "EMIRATES NBD has been added to Arvo Wallet")
    }
    .background(Color(hex: "#F4F4F1"))
}
