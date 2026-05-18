//
//  ReferralCodeStepView.swift
//  Arvo
//

import SwiftUI
import DesignSystem

struct ReferralCodeStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            iconBadge

            inputField

            if let errorMessage = viewModel.userData.referralCodeError, !viewModel.userData.referralCodeApplied {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(KYCColors.warningBase)
                    Text(errorMessage)
                        .font(.blinker(size: 14))
                        .foregroundColor(KYCColors.warningBase)
                }
            }

            if viewModel.userData.referralCodeApplied {
                Text("You'll receive \(currencyAmount(150)) as a reward after you make your first \(currencyAmount(500)) investment")
                    .font(.blinker(size: 14))
                    .foregroundColor(KYCColors.sand4)
            }
        }
    }

    private var iconBadge: some View {
        ZStack {
            Circle()
                .fill(KYCColors.successLighter)
                .frame(width: 40, height: 40)
            Image(systemName: viewModel.userData.referralCodeApplied ? "checkmark" : "person.2.fill")
                .font(.system(size: viewModel.userData.referralCodeApplied ? 16 : 14, weight: .semibold))
                .foregroundColor(KYCColors.successDark)
        }
    }

    private var inputField: some View {
        let isApplied = viewModel.userData.referralCodeApplied
        let hasError = viewModel.userData.referralCodeError != nil && !isApplied
        let outlineColor: Color = isApplied ? KYCColors.successDark
            : hasError ? KYCColors.warningBase
            : KYCColors.cardOutline1

        return HStack(spacing: 8) {
            TextField("Enter code",
                      text: Binding(
                        get: { viewModel.userData.referralCode },
                        set: { newValue in
                            viewModel.updateUserData(\.referralCode, value: newValue)
                            viewModel.updateUserData(\.referralCodeError, value: nil)
                            viewModel.updateUserData(\.referralCodeApplied, value: false)
                        }
                      ))
                .font(.blinker(size: 16))
                .foregroundColor(.black)
                .disabled(isApplied)

            if isApplied {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 18))
                    .foregroundColor(KYCColors.successDark)
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 44)
        .background(KYCColors.cardFillMedium)
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(outlineColor, lineWidth: 1))
    }

    private func currencyAmount(_ amount: Int) -> String {
        "₿ \(amount)"
    }
}
