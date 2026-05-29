//
//  RewardsBalanceSection.swift
//  Arvo
//
//  Balance card on the Rewards screen — title + amount + (optional) lock
//  disclaimer + two-button row. Pure presentation; all side-effects flow
//  out through closure inputs.
//

import CommonDomain
import DesignSystem
import SwiftUI

struct RewardsBalanceSection: View {
    let balance: Amount
    let isVerified: Bool
    let onGetVerified: () -> Void
    let onApplyToInvestment: () -> Void
    let onHowToEarn: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            balanceBlock
            if showsLockDisclaimer {
                lockDisclaimer
            }
            actionRow
        }
        .background(Color.white)
        .cornerRadius(16)
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.strokeSoft100, lineWidth: 1)
        }
    }

    // MARK: - Subviews

    private var balanceBlock: some View {
        VStack(spacing: 4) {
            Text(NSLocalizedString("rewards.balance.title", comment: ""))
                .font(.blinker(size: 14))
                .foregroundColor(Color.textDarkBrownGray)

            CurrencyText(
                value: balance.majorUnitsValue,
                font: .blinkerSemiBold(size: 36),
                fontSize: 36,
                color: balanceColor
            )
            .frame(height: 44)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 16)
        .padding(.bottom, 12)
    }

    private var balanceColor: Color {
        balance.minorUnits == 0 ? Color.textSoft400 : Color.textVeryDarkGray
    }

    private var lockDisclaimer: some View {
        HStack(alignment: .top, spacing: 9) {
            Image(systemName: "lock")
                .font(.system(size: 14))
                .frame(width: 16, height: 16)
                .foregroundColor(Color.textSoft300)
            Text(NSLocalizedString("rewards.balance.lockNote", comment: ""))
                .font(.blinker(size: 14))
                .foregroundColor(Color.textSoft300)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(EdgeInsets(top: 10, leading: 11, bottom: 10, trailing: 8))
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.lockDisclaimerBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.lockDisclaimerStroke, lineWidth: 1)
                )
        )
        .padding(.horizontal, 12)
    }

    private var actionRow: some View {
        VStack(spacing: 10) {
            primaryActionButton
            secondaryActionButton
        }
        .padding(12)
    }

    @ViewBuilder
    private var primaryActionButton: some View {
        if isVerified {
            applyToInvestmentButton
        }
        if !isVerified {
            getVerifiedButton
        }
    }

    private var applyToInvestmentButton: some View {
        PrimaryButton(
            title: NSLocalizedString("rewards.cta.applyToInvestment", comment: ""),
            style: .primary,
            systemIconName: "plus",
            borderMode: .medium,
            widthMode: .fullWidth,
            action: onApplyToInvestment
        )
        .frame(maxWidth: .infinity)
    }

    private var getVerifiedButton: some View {
        PrimaryButton(
            title: NSLocalizedString("rewards.cta.getVerified", comment: ""),
            style: .primary,
            borderMode: .medium,
            widthMode: .fullWidth,
            action: onGetVerified
        )
        .frame(maxWidth: .infinity)
    }

    private var secondaryActionButton: some View {
        PrimaryButton(
            title: NSLocalizedString("rewards.cta.howToEarn", comment: ""),
            style: .secondary,
            borderMode: .medium,
            widthMode: .fullWidth,
            action: onHowToEarn
        )
        .frame(maxWidth: .infinity)
    }

    // MARK: - Helpers

    private var showsLockDisclaimer: Bool {
        isVerified && balance.minorUnits > 0
    }
}
