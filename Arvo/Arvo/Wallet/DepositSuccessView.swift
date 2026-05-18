//
//  DepositSuccessView.swift
//  Arvo
//
//  Step inside `DepositSheet` shown after a deposit completes. Layout mirrors
//  the figma "Status Drawer" node (file eml4D4L6Htody8ALzTrDkL, 673:378052),
//  but the drawer chrome (overlay, rounded-top, bottom positioning) is
//  delegated to the surrounding resizable sheet — this view only renders the
//  swappable content.
//

import DesignSystem
import SwiftUI

struct DepositSuccessView: View {
    let depositedAmount: Double
    let newBalance: Double
    /// Invoked when the user taps "Explore Properties". The caller is
    /// expected to both dismiss the deposit sheet and switch the app to
    /// the properties tab.
    let onExploreProperties: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            successBadge
            title
            depositedSubtitle
            balanceBlock
            footer.padding(.top, 16)
        }
        .padding(.horizontal, 16)
        .padding(.top, 32)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity)
    }

    // MARK: - Badge

    /// 64×64 circle, `state/success/lighter` background, 24×24 shield icon.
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

    // MARK: - Title

    /// 30pt Blinker SemiBold, `text/sub-600`, -0.3 letter-spacing.
    private var title: some View {
        Text("Deposit successful")
            .font(.blinkerSemiBold(size: 30))
            .foregroundColor(.textDarkBrownGray)
            .tracking(-0.3)
    }

    // MARK: - Subtitle

    /// `[16×16 dirham] X have been added to Arvo Wallet` — Blinker Regular
    /// 16pt, color `Basic Shades/Sand 5` (#6A635F).
    private var depositedSubtitle: some View {
        HStack(spacing: 4) {
            Image.dirhamSign
                .renderingMode(.template)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 16, height: 16)
                .foregroundColor(.sand5)
            Text("\(formatted(depositedAmount)) have been added to Arvo Wallet")
                .font(.blinker(size: 16))
                .foregroundColor(.sand5)
        }
    }

    // MARK: - Balance

    /// "Balance" label + balance amount with leading dirham icon (24×24).
    private var balanceBlock: some View {
        VStack(spacing: 2) {
            Text("Balance")
                .font(.blinker(size: 14))
                .foregroundColor(.textDarkBrownGray)
            HStack(spacing: 0) {
                Image.dirhamSign
                    .renderingMode(.template)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 24, height: 24)
                    .foregroundColor(.textVeryDarkGray)
                Text(formatted(newBalance))
                    .font(.blinkerSemiBold(size: 24))
                    .foregroundColor(.textVeryDarkGray)
            }
        }
        .padding(.top, 6)
    }

    // MARK: - Footer

    /// "Explore Properties" with a trailing right-arrow icon. `PrimaryButton`
    /// supports only a leading icon, so this is built manually to keep the
    /// arrow on the trailing edge per the figma.
    private var footer: some View {
        Button(action: onExploreProperties) {
            HStack(spacing: 6) {
                Spacer()
                Text("Explore Properties")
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

    // MARK: - Helpers

    private func formatted(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.usesGroupingSeparator = true
        formatter.maximumFractionDigits = value.truncatingRemainder(dividingBy: 1) == 0 ? 0 : 2
        return formatter.string(from: NSNumber(value: value)) ?? String(Int(value))
    }
}

#Preview {
    DepositSuccessView(
        depositedAmount: 2000,
        newBalance: 2000,
        onExploreProperties: {}
    )
    .background(Color.uiBackground)
}
