//
//  VerificationProgressPopup.swift
//  Arvo
//
//  Created by Konrad on 01.03.2026.
//

import SwiftUI
import DesignSystem

enum VerificationPopupState {
    case inProgress
    case complete
}

struct VerificationProgressPopup: View {
    let state: VerificationPopupState
    let onClose: () -> Void
    var onProceed: (() -> Void)? = nil

    var body: some View {
        ZStack {
            // Dimmed background
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .onTapGesture {
                    // Don't dismiss on background tap
                }

            // Popup card
            VStack(spacing: 16) {
                switch state {
                case .inProgress:
                    inProgressContent
                case .complete:
                    completeContent
                }
            }
            .padding(24)
            .background(Color.white)
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: 10)
            .padding(.horizontal, 32)
        }
    }

    // MARK: - In Progress Content
    private var inProgressContent: some View {
        VStack(spacing: 16) {
            ProgressView()
                .controlSize(.large)
                .tint(.primaryOrange)
                .padding(.top, 8)

            Text("Verification in Progress")
                .font(.blinkerBold(size: 24))
                .foregroundColor(.textVeryDarkGray)
                .multilineTextAlignment(.center)

            VStack(spacing: 4) {
                Text("This usually takes less than minute")
                    .font(.blinker(size: 16))
                    .foregroundColor(.textDarkBrownGray)

                Text("We will notify you once its done")
                    .font(.blinker(size: 16))
                    .foregroundColor(.textDarkBrownGray)
            }
            .multilineTextAlignment(.center)

            Button {
                onClose()
            } label: {
                Text("Close")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(.textVeryDarkGray)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.mortar3, lineWidth: 1)
                    )
            }
            .padding(.top, 4)
        }
    }

    // MARK: - Complete Content
    private var completeContent: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 56))
                .foregroundColor(.secondaryGreen2)
                .padding(.top, 8)

            Text("Verification complete")
                .font(.blinkerBold(size: 24))
                .foregroundColor(.textVeryDarkGray)
                .multilineTextAlignment(.center)

            Text("Your identity has been successfully verified")
                .font(.blinker(size: 16))
                .foregroundColor(.textDarkBrownGray)
                .multilineTextAlignment(.center)

            Button {
                onProceed?() ?? onClose()
            } label: {
                Text("Proceed To Checkout")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.primaryOrange)
                    .cornerRadius(12)
            }
            .padding(.top, 4)
        }
    }
}

#Preview("In Progress") {
    VerificationProgressPopup(
        state: .inProgress,
        onClose: {}
    )
}

#Preview("Complete") {
    VerificationProgressPopup(
        state: .complete,
        onClose: {},
        onProceed: {}
    )
}
