//
//  WithdrawConfirmationSheet.swift
//  Arvo
//

import SwiftUI
import DesignSystem

struct WithdrawConfirmationSheet: View {
    let onConfirm: () -> Void
    let onCancel: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Withdraw investment")
                .font(.blinkerBold(size: 24))
                .foregroundColor(.textVeryDarkGray)
                .padding(.top, 8)

            Text("You can withdraw your investment within ")
                .font(.blinker(size: 16))
                .foregroundColor(.textVeryDarkGray)
            + Text("48 hours")
                .font(.blinkerBold(size: 16))
                .foregroundColor(.textVeryDarkGray)
            + Text(" of making it")
                .font(.blinker(size: 16))
                .foregroundColor(.textVeryDarkGray)

            VStack(alignment: .leading, spacing: 4) {
                Text("Are you sure you want to withdraw your investment?")
                    .font(.blinker(size: 16))
                    .foregroundColor(.textVeryDarkGray)
                Text("You will no longer be participating as an investor in this property.")
                    .font(.blinker(size: 16))
                    .foregroundColor(.textVeryDarkGray)
            }

            Spacer(minLength: 0)

            VStack(spacing: 12) {
                PrimaryButton(
                    title: "Yes, withdraw investment",
                    style: .primary,
                    widthMode: .fullWidth,
                    action: onConfirm
                )

                PrimaryButton(
                    title: "Cancel",
                    style: .secondary,
                    widthMode: .fullWidth,
                    action: onCancel
                )
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 24)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.uiBackground)
    }
}

#Preview {
    Color.gray.opacity(0.3)
        .ignoresSafeArea()
        .sheet(isPresented: .constant(true)) {
            WithdrawConfirmationSheet(onConfirm: {}, onCancel: {})
                .presentationDetents([.height(340)])
        }
}
