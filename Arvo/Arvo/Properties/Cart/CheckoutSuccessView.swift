//
//  CheckoutSuccessView.swift
//  Arvo
//
//  Terminal step shown after a successful checkout. Layout mirrors
//  `DepositSuccessView` but with the "Congratulations!" copy and a
//  "View Portfolio" CTA.
//

import DesignSystem
import CommonDomain
import PaymentsDomain
import SwiftUI

struct CheckoutSuccessView: View {
    let investedAmount: Amount
    /// Tapped from the "View Portfolio →" CTA. Caller dismisses the sheet
    /// and switches the app to the portfolio tab.
    let onViewPortfolio: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            successBadge
            title
            subtitle
            investedBlock
            footer.padding(.top, 16)
        }
        .padding(.horizontal, 16)
        .padding(.top, 32)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity)
    }

    private var successBadge: some View {
        ZStack {
            Circle()
                .fill(Color.successLighter)
                .frame(width: 64, height: 64)
            Image(systemName: "checkmark.shield.fill")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 24, height: 24)
                .foregroundColor(.textDarkBrownGray)
        }
    }

    private var title: some View {
        Text("Congratulations!")
            .font(.blinkerSemiBold(size: 30))
            .foregroundColor(.textDarkBrownGray)
            .tracking(-0.3)
    }

    private var subtitle: some View {
        Text("You've successfully invested and are growing your Portfolio")
            .font(.blinker(size: 16))
            .foregroundColor(.sand5)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
    }

    private var investedBlock: some View {
        VStack(spacing: 2) {
            Text("Invested Amount")
                .font(.blinker(size: 14))
                .foregroundColor(.textDarkBrownGray)
            HStack(spacing: 0) {
                Image.dirhamSign
                    .renderingMode(.template)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 24, height: 24)
                    .foregroundColor(.textVeryDarkGray)
                Text(formatted(investedAmount))
                    .font(.blinkerSemiBold(size: 24))
                    .foregroundColor(.textVeryDarkGray)
            }
        }
        .padding(.top, 6)
    }

    private var footer: some View {
        Button(action: onViewPortfolio) {
            HStack(spacing: 6) {
                Spacer()
                Text("View Portfolio")
                    .font(.blinkerSemiBold(size: 16))
                    .foregroundColor(.white)
                Image(systemName: "arrow.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color.primaryOrange)
            .cornerRadius(12)
        }
    }

    private func formatted(_ amount: Amount) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.usesGroupingSeparator = true
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount.majorUnitsValue))
            ?? String(Int(amount.majorUnitsValue))
    }
}
