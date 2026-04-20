//
//  WithdrawSuccessToast.swift
//  Arvo
//

import SwiftUI
import DesignSystem

struct WithdrawSuccessToast: View {
    let amount: Double
    let onGoToWallet: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 8) {
                Text("Successfully withdrawn")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(.textVeryDarkGray)

                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 16))
                    .foregroundColor(.secondaryGreen2)

                Spacer()

                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.textDarkBrownGray)
                }
            }

            HStack(spacing: 6) {
                CurrencyText.semiBold(value: amount, size: 14, color: .textDarkBrownGray)

                Text("Investment withdrawn")
                    .font(.blinker(size: 14))
                    .foregroundColor(.textDarkBrownGray)

                Spacer()

                Button(action: onGoToWallet) {
                    Text("Go to Wallet")
                        .font(.blinkerSemiBold(size: 14))
                        .foregroundColor(.textVeryDarkGray)
                        .underline()
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12).stroke(Color.sand8, lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
        .padding(.horizontal, 12)
    }
}

#Preview {
    ZStack(alignment: .bottom) {
        Color.gray.opacity(0.2).ignoresSafeArea()
        WithdrawSuccessToast(amount: 500, onGoToWallet: {}, onDismiss: {})
            .padding(.bottom, 100)
    }
}
