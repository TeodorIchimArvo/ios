//
//  CheckoutEntryView.swift
//  Arvo
//
//  Entry step of the checkout sheet. Displays the reservation countdown
//  pill, total investment, payment-method row, optional fee and rewards
//  lines, plus the Pay button (orange for most methods, the black Apple-
//  Pay style for Apple Pay).
//

import DesignSystem
import PaymentsDomain
import SwiftUI

struct CheckoutEntryView: View {
    @ObservedObject var viewModel: CheckoutViewModel
    var onSelectPayment: () -> Void
    @State private var activeInfoDrawer: InfoDrawerContent?

    var body: some View {
        // Intrinsic-height VStack (not a ScrollView): the resizable sheet
        // sizes itself to this content's height. A ScrollView would report
        // the full available height as its preferred size, pinning the sheet
        // at full height with the form stranded above the keyboard. With an
        // intrinsic height the sheet hugs the content. Mirrors
        // `DepositAmountView`.
        VStack(alignment: .leading, spacing: 12) {
            if let errorMessage = viewModel.errorMessage {
                errorBanner(message: errorMessage)
            }
            header
            HStack(alignment: .bottom) {
                totalBlock
                Spacer()
                paymentTagline
            }
            paymentMethodRow
            rewardsToggleRow
            if showsBreakdown {
                dashedDivider
            }
            if viewModel.applyRewards, viewModel.rewardsDeduction.minorUnits > 0 {
                rewardsAppliedRow
            }
            if viewModel.hasConvenienceFee, viewModel.selection != nil {
                convenienceFeeRow
            }
            payButton
                .padding(.top, 4)
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.uiBackground)
        .infoDrawer($activeInfoDrawer)
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .center) {
            Text("Checkout")
                .font(.blinkerSemiBold(size: 24))
                .foregroundColor(.sand2)
            Spacer()
            reservationPill
        }
    }

    private var reservationPill: some View {
        HStack(spacing: 6) {
            Image(systemName: "clock")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.textDarkBrown)
            Text("Reserved · \(viewModel.countdownDisplay)")
                .font(.blinkerSemiBold(size: 12))
                .foregroundColor(.textDarkBrown)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.white)
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.sand7.opacity(0.4), lineWidth: 1)
        )
        .opacity(viewModel.order == nil ? 0 : 1)
    }

    // MARK: - Total + tagline

    private var totalBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Total Investment")
                .font(.blinker(size: 14))
                .foregroundColor(.textDarkBrown)
            HStack(spacing: 0) {
                Image.dirhamSign
                    .renderingMode(.template)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 20, height: 20)
                    .foregroundColor(.textVeryDarkGray)
                Text(viewModel.cartTotalDisplay)
                    .font(.blinkerSemiBold(size: 24))
                    .foregroundColor(.textVeryDarkGray)
            }
        }
    }

    private var paymentTagline: some View {
        HStack(spacing: 6) {
            Text("Pay via")
                .font(.blinker(size: 12))
                .foregroundColor(.sand5)
            Image.creditCard
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 16, height: 16)
            Text("Debit Card")
                .font(.blinker(size: 12))
                .foregroundColor(.sand5)
            Text("|")
                .font(.blinker(size: 12))
                .foregroundColor(.sand5)
            Image.bankAccount
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 16, height: 16)
            Text("Wire")
                .font(.blinker(size: 12))
                .foregroundColor(.sand5)
        }
    }

    // MARK: - Payment method row

    private var paymentMethodRow: some View {
        Button(action: onSelectPayment) {
            WalletCellContainer {
                HStack(spacing: 12) {
                    selectedIcon
                    if let display = selectedPaymentMethodDisplay {
                        Text(display)
                            .font(.blinkerSemiBold(size: 14))
                            .foregroundColor(.textDarkBrown)
                    } else {
                        Text("Choose a Payment Method")
                            .font(.blinkerSemiBold(size: 14))
                            .foregroundColor(.placeholderBrown)
                    }
                    Spacer()
                    if case .wallet = viewModel.selection {
                        walletBalanceTrailing
                    }
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.buttonDarkGray)
                }
                .frame(minHeight: 24)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Rewards + fee rows

    /// True when at least one breakdown line (rewards applied / convenience
    /// fee) is visible — gates the dashed separator above them.
    private var showsBreakdown: Bool {
        let rewardsShown = viewModel.applyRewards && viewModel.rewardsDeduction.minorUnits > 0
        let feeShown = viewModel.hasConvenienceFee && viewModel.selection != nil
        return rewardsShown || feeShown
    }

    private var dashedDivider: some View {
        Rectangle()
            .stroke(style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
            .foregroundColor(Color.cardOutline)
            .frame(maxWidth: .infinity)
            .frame(height: 1)
    }

    private var rewardsToggleRow: some View {
        HStack {
            Checkbox(isChecked: applyRewardsBinding, label: "I want to apply my Rewards")
            Spacer()
            HStack(spacing: 4) {
                Text("Balance:")
                    .font(.blinker(size: 12))
                    .foregroundColor(.textDarkBrown)
                Image.dirhamSign
                    .renderingMode(.template)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 10, height: 10)
                    .foregroundColor(.textDarkBrown)
                Text(viewModel.rewardsBalanceDisplay)
                    .font(.blinkerSemiBold(size: 12))
                    .foregroundColor(.textDarkBrown)
            }
        }
    }

    private var rewardsAppliedRow: some View {
        HStack {
            Text("Rewards applied")
                .font(.blinker(size: 14))
                .foregroundColor(.textDarkBrown)
            Spacer()
            HStack(spacing: 2) {
                Text("-")
                Image.dirhamSign
                    .renderingMode(.template)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 10, height: 10)
                Text(viewModel.rewardsDeductionDisplay)
            }
            .font(.blinker(size: 14))
            .foregroundColor(.textDarkBrown)
        }
        .padding(.horizontal, 4)
    }

    private var convenienceFeeRow: some View {
        HStack {
            Text("Convenience Fee")
                .font(.blinker(size: 14))
                .foregroundColor(.textDarkBrown)
            ConvenienceFeeInfoButton(activeInfoDrawer: $activeInfoDrawer)
            Spacer()
            HStack(spacing: 4) {
                Text("\(CheckoutFeeCalculator.convenienceFeeRatePercent)%")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundColor(.textDarkBrown)
                HStack(spacing: 2) {
                    Text("(")
                    Image.dirhamSign
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 10, height: 10)
                    Text(viewModel.convenienceFeeDisplay)
                    Text(")")
                }
                .font(.blinker(size: 14))
                .foregroundColor(.textDarkBrown)
            }
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Pay button

    @ViewBuilder
    private var payButton: some View {
        if case .applePay = viewModel.selection {
            applePayButton
        } else {
            primaryPayButton
        }
    }

    private var primaryPayButton: some View {
        let isEnabled = viewModel.isFormValid
        return Button(action: { Task { await viewModel.submit() } }) {
            HStack(spacing: 6) {
                Spacer()
                if viewModel.isSubmitting {
                    Text("Processing…")
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundColor(.white)
                } else if viewModel.selection != nil {
                    Text("Pay")
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundColor(.white)
                    Image.dirhamSign
                        .renderingMode(.template)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 14, height: 14)
                        .foregroundColor(.white)
                    Text(viewModel.payableTotalDisplay)
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundColor(.white)
                    Image(systemName: "arrow.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                } else {
                    Text("Pay")
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundColor(.white)
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.primaryOrange.opacity(isEnabled ? 1 : 0.6))
            .cornerRadius(12)
        }
        .disabled(!isEnabled)
    }

    private var applePayButton: some View {
        Button(action: { Task { await viewModel.submit() } }) {
            HStack(spacing: 6) {
                Text("Pay")
                    .font(.system(size: 18, weight: .semibold))
                Image.dirhamSign
                    .renderingMode(.template)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 14, height: 14)
                Text(viewModel.payableTotalDisplay)
                    .font(.system(size: 18, weight: .semibold))
                Text("with")
                    .font(.system(size: 18, weight: .regular))
                Image.applePay
                    .renderingMode(.template)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(height: 22)
            }
        }
        .buttonStyle(WalletApplePayButtonStyle())
        .disabled(!viewModel.isFormValid)
    }

    // MARK: - Error banner

    private func errorBanner(message: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Oops! Something went wrong")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundColor(.white)
                Text(message)
                    .font(.blinker(size: 12))
                    .foregroundColor(.white.opacity(0.9))
            }
            Spacer()
            Button(action: { viewModel.errorMessage = nil }) {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.primaryOrange)
        .cornerRadius(8)
    }

    // MARK: - Derived UI helpers

    private var applyRewardsBinding: Binding<Bool> {
        Binding(
            get: { viewModel.applyRewards },
            set: { viewModel.applyRewards = $0 }
        )
    }

    private var selectedPaymentMethodDisplay: String? {
        switch viewModel.selection {
        case .savedCard(let id):
            guard let card = viewModel.savedCards.first(where: { $0.id == id }) else { return nil }
            return "\(card.brand?.displayName ?? "Card") \(formatLastFour(card.lastFour))"
        case .newCardWithToken(_, let brand, let lastFour, _):
            return "\(brand?.displayName ?? "Card") \(formatLastFour(lastFour))"
        case .applePay:
            return "Apple Pay"
        case .newCard:
            return "New Card"
        case .wire:
            return "Wire Transfer"
        case .wallet:
            return "Arvo Wallet"
        case .none:
            return nil
        }
    }

    private var selectedBadgeImage: Image? {
        switch viewModel.selection {
        case .savedCard(let id):
            guard let card = viewModel.savedCards.first(where: { $0.id == id }) else { return nil }
            return .cardBrand(for: card.brand?.displayName)
        case .newCardWithToken(_, let brand, _, _):
            return .cardBrand(for: brand?.displayName)
        case .applePay:
            return .applePay
        case .newCard:
            return .creditCard
        case .wire:
            return .bankAccount
        case .wallet:
            return .walletTab
        case .none:
            return nil
        }
    }

    /// Card brands / Apple Pay sit inside the bordered `PaymentBrandBadge`
    /// tile; wallet / wire / new-card render as a plain template icon.
    private var usesBrandBadge: Bool {
        switch viewModel.selection {
        case .savedCard, .newCardWithToken, .applePay:
            return true
        case .wallet, .wire, .newCard, .none:
            return false
        }
    }

    @ViewBuilder
    private var selectedIcon: some View {
        if let badge = selectedBadgeImage {
            if usesBrandBadge {
                PaymentBrandBadge(badge)
            } else {
                badge
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundColor(.sand7)
            }
        }
    }

    private var walletBalanceTrailing: some View {
        HStack(spacing: 4) {
            Text("Balance:")
                .font(.blinker(size: 14))
                .foregroundColor(.sand5)
            HStack(spacing: 2) {
                Image.dirhamSign
                    .renderingMode(.template)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 14, height: 14)
                    .foregroundColor(.textDarkBrown)
                Text(viewModel.walletBalanceDisplay)
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundColor(.textDarkBrown)
            }
        }
    }

    private func formatLastFour(_ value: String?) -> String {
        guard let value, !value.isEmpty else { return "" }
        return "•••• \(value)"
    }
}
