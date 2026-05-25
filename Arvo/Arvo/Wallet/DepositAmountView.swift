//
//  DepositAmountView.swift
//  Arvo
//
//  The amount-input step of the deposit flow. Owned by `DepositSheet`,
//  which holds the view model (`DepositViewModel`) so form state +
//  derived values survive step transitions. This view reads everything
//  off the VM — it does not own any deposit state itself.
//

import DesignSystem
import PassKit
import CommonDomain
import PaymentsDomain
import SwiftUI

struct DepositAmountView: View {

    // MARK: - Stored properties

    @ObservedObject var viewModel: DepositViewModel
    let currentBalance: Double
    var onSelectPayment: () -> Void
    @State private var activeInfoDrawer: InfoDrawerContent?

    private static let quickSelectAmounts: [Int] = [1000, 2000, 5000]

    // MARK: - Body

    var body: some View {
        // Intrinsic-height VStack (not a ScrollView): the resizable sheet
        // sizes itself to this content's height. A ScrollView would report
        // the full available height as its preferred size, pinning the sheet
        // at full height with a large empty band above the keyboard. With an
        // intrinsic height, SwiftUI's keyboard avoidance lifts the form just
        // above the keyboard and the sheet hugs it.
        VStack(alignment: .leading, spacing: 12) {
            title
            amountSection
            paymentMethodSection
            if viewModel.isFormValid, viewModel.hasConvenienceFee {
                convenienceFeeRow
            }
            submitButton
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.uiBackground)
        .infoDrawer($activeInfoDrawer)
    }

    // MARK: - Subviews

    private var title: some View {
        Text("Deposit Funds")
            .font(.blinkerSemiBold(size: 24))
            .foregroundColor(.sand2)
            .padding(.bottom, 24)
    }

    private var amountSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                WalletSectionHeader("Enter Deposit Amount")
                Spacer()
                HStack(spacing: 4) {
                    Text("Balance:")
                        .font(.blinker(size: 12))
                        .foregroundColor(Color.textDarkBrown)
                    CurrencyText.semiBold(value: currentBalance, size: 12)
                }
            }

            WalletCellContainer {
                HStack(spacing: 8) {
                    HStack(spacing: 4) {
                        Image.dirhamSign
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 16, height: 16)
                            .foregroundColor(.buttonDarkGray)

                        TextField("0,00", text: amountBinding)
                            .font(.blinkerSemiBold(size: 20))
                            .foregroundStyle(.black)
                            .keyboardType(.decimalPad)
                            .fixedSize(horizontal: true, vertical: false)
                    }

                    Spacer(minLength: 8)

                    HStack(spacing: 6) {
                        ForEach(Self.quickSelectAmounts, id: \.self) { value in
                            quickSelectChip(value: value)
                        }
                    }
                }
            }

            if let errorMessage = viewModel.errorMessage {
                errorRow(message: errorMessage)
            }
        }
    }

    private var paymentMethodSection: some View {
        Button(action: onSelectPayment) {
            WalletCellContainer {
                HStack(spacing: 12) {
                    if let badge = selectedBadgeImage {
                        PaymentBrandBadge(badge)
                    }
                    if let display = selectedPaymentMethodDisplay {
                        Text(display)
                            .font(.blinkerSemiBold(size: 14))
                            .foregroundColor(Color.textDarkBrown)
                    } else {
                        Text("Choose Payment Method")
                            .font(.blinkerSemiBold(size: 14))
                            .lineSpacing(0)
                            .foregroundColor(Color.placeholderBrown)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.buttonDarkGray)
                }
                .frame(minHeight: 24)
            }
        }
        .buttonStyle(.plain)
    }

    private var convenienceFeeRow: some View {
        HStack {
            Text("Convenience Fee")
                .font(.blinker(size: 14))
                .foregroundColor(Color.textDarkBrown)
            ConvenienceFeeInfoButton(activeInfoDrawer: $activeInfoDrawer)
            Spacer()
            HStack(spacing: 4) {
                Text("\(DepositAmountMath.convenienceFeeRatePercent)%")
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundColor(Color.textDarkBrown)
                HStack(spacing: 2) {
                    Text("(")
                    Image.dirhamSign
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 10, height: 10)
                    Text("\(Int(viewModel.convenienceFee.majorUnitsValue.rounded()))")
                    Text(")")
                }
                .font(.blinker(size: 14))
                .foregroundColor(Color.textDarkBrown)
            }
        }
        .padding(.horizontal, 4)
    }

    @ViewBuilder
    private var submitButton: some View {
        if isApplePaySelected {
            applePayButton
                .padding(.top, 4)
        } else {
            depositButton
                .padding(.top, 4)
        }
    }

    /// Custom primary submit — matches `PrimaryButton(.primary)` chrome but
    /// renders the title as `"Deposit"` + dirham icon + amount so the
    /// currency appears inline with its symbol rather than as the literal
    /// "AED" text.
    private var depositButton: some View {
        let isEnabled = viewModel.isFormValid && !viewModel.isSubmitting
        return Button(action: { Task { await viewModel.submit() } }) {
            HStack(spacing: 6) {
                Spacer()
                if viewModel.isSubmitting {
                    Text("Processing…")
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundColor(.white)
                } else if viewModel.isFormValid {
                    Text("Deposit")
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundColor(.white)
                    Image.dirhamSign
                        .renderingMode(.template)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 14, height: 14)
                        .foregroundColor(.white)
                    Text(viewModel.totalChargeDisplay)
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundColor(.white)
                } else {
                    Text("Deposit")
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

    /// Custom Apple Pay submit — "Pay <dirham> <total> with  Pay".
    /// PassKit's `PayWithApplePayButton` can't include the amount inside
    /// the button (Apple's HIG technically forbids customization), so the
    /// button is rendered manually using the Apple Pay logo from
    /// DesignSystem.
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
                Text(viewModel.totalChargeDisplay)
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
        .disabled(!viewModel.isFormValid || viewModel.isSubmitting)
    }

    // MARK: - Derived UI state

    private var isApplePaySelected: Bool {
        if case .applePay = viewModel.selection { return true }
        return false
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
        case .none:
            return nil
        }
    }

    private var amountBinding: Binding<String> {
        Binding(
            get: { viewModel.amount },
            set: { viewModel.updateAmount($0) }
        )
    }

    // MARK: - Helpers

    private func quickSelectChip(value: Int) -> some View {
        let isSelected = viewModel.amount == "\(value)"
        return Button(action: { viewModel.updateAmount("\(value)") }) {
            HStack(spacing: 2) {
                Image.dirhamSign
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 9, height: 9)
                    .foregroundColor(.buttonDarkGray)
                Text("\(value)")
                    .font(.blinker(size: 12))
                    .foregroundColor(.buttonDarkGray)
            }
            .padding(6)
            .background(isSelected ? Color.mortar4 : Color.uiBackground)
            .cornerRadius(4)
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.sand7, lineWidth: isSelected ? 1 : 0)
            )
        }
        .buttonStyle(.plain)
    }

    private func errorRow(message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.primaryOrange)
            Text(message)
                .font(.blinker(size: 14))
                .foregroundStyle(Color.primaryOrange)
            Spacer()
        }
    }

    private func formatLastFour(_ value: String?) -> String {
        guard let value, !value.isEmpty else { return "" }
        return "•••• \(value)"
    }
}
