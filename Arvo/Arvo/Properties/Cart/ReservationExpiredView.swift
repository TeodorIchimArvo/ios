//
//  ReservationExpiredView.swift
//  Arvo
//
//  Terminal step shown when the 10-minute order reservation runs out
//  before the user submits. The user closes the sheet and returns to
//  the cart with their items intact.
//

import DesignSystem
import SwiftUI

struct ReservationExpiredView: View {
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            badge
            Text("Reservation expired")
                .font(.blinkerSemiBold(size: 24))
                .foregroundColor(.textDarkBrownGray)
                .padding(.top, 4)
            Text("Your 10-minute checkout reservation has expired. Please try again.")
                .font(.blinker(size: 16))
                .foregroundColor(.sand5)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            Button(action: onClose) {
                HStack {
                    Spacer()
                    Text("Close")
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color.primaryOrange)
                .cornerRadius(12)
            }
            .padding(.top, 16)
        }
        .padding(.horizontal, 16)
        .padding(.top, 32)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity)
    }

    private var badge: some View {
        ZStack {
            Circle()
                .fill(Color.primaryOrange.opacity(0.15))
                .frame(width: 64, height: 64)
            Image(systemName: "clock.fill")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 28, height: 28)
                .foregroundColor(.primaryOrange)
        }
    }
}
