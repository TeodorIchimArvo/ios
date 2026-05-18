//
//  MarketingConsentStepView.swift
//  Arvo
//

import SwiftUI
import DesignSystem

struct MarketingConsentStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            iconBadge

            consentToggle

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundStyle(Color.primaryOrange)
            }
        }
    }

    private var iconBadge: some View {
        ZStack(alignment: .topTrailing) {
            ZStack {
                Circle()
                    .fill(KYCColors.infoLighter)
                    .frame(width: 40, height: 40)
                Image(systemName: "envelope")
                    .font(.system(size: 16))
                    .foregroundColor(KYCColors.infoBase)
            }
            Circle()
                .fill(Color.primaryOrange)
                .frame(width: 8, height: 8)
                .offset(x: -2, y: 2)
        }
    }

    private var consentToggle: some View {
        Button(action: {
            viewModel.updateUserData(\.marketingConsent, value: !viewModel.userData.marketingConsent)
        }) {
            HStack(alignment: .top, spacing: 12) {
                checkbox(isOn: viewModel.userData.marketingConsent)
                VStack(alignment: .leading, spacing: 4) {
                    Text("I agree to receive updates and marketing communications")
                        .font(.blinkerSemiBold(size: 14))
                        .foregroundColor(KYCColors.sand2)
                        .multilineTextAlignment(.leading)
                    Text("You can unsubscribe anytime")
                        .font(.blinker(size: 12))
                        .foregroundColor(KYCColors.sand5)
                }
                Spacer(minLength: 0)
            }
            .padding(16)
            .background(KYCColors.cardFillMedium)
            .cornerRadius(12)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(KYCColors.cardOutline1, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func checkbox(isOn: Bool) -> some View {
        RoundedRectangle(cornerRadius: 4)
            .stroke(isOn ? Color.primaryOrange : KYCColors.cardOutline1, lineWidth: 1.5)
            .background(RoundedRectangle(cornerRadius: 4).fill(isOn ? Color.primaryOrange : Color.clear))
            .frame(width: 20, height: 20)
            .overlay {
                if isOn {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                }
            }
    }
}
