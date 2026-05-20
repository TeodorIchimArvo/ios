//
//  ChoosePaymentMethodView.swift
//  Arvo
//
//  Payment-method picker inside the checkout sheet. Two-section layout:
//  RECOMMENDED (Arvo Wallet, Wire Transfer — no convenience fee) and
//  ALTERNATIVE (Apple Pay, saved cards, + Add A Debit Card — 2% fee).
//  "+ Add A Bank" is intentionally omitted in v1.
//

import DesignSystem
import PaymentsDomain
import SwiftUI

struct ChoosePaymentMethodView: View {
    @ObservedObject var viewModel: CheckoutViewModel
    @State private var activeInfoDrawer: InfoDrawerContent?
    var onBack: () -> Void
    var onWalletSelected: () -> Void
    var onWireSelected: () -> Void
    var onSavedCardSelected: (SavedCard) -> Void
    var onApplePaySelected: () -> Void
    var onAddCardTapped: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            recommendedSection
            alternativeSection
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
        HStack(spacing: 12) {
            CircledButton(type: .back) { onBack() }
            Text("Choose Payment Method")
                .font(.blinkerSemiBold(size: 24))
                .foregroundColor(.sand2)
            Spacer()
        }
        .padding(.bottom, 8)
    }

    // MARK: - Sections

    private var recommendedSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader(
                title: "Recommended Payment Methods",
                subtitle: "No convenience fee"
            )
            walletRow
            wireRow
        }
    }

    private var alternativeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionHeader(
                title: "Alternative Payment Methods",
                subtitle: "A convenience fee may apply when using alternative payment methods"
            )
            if viewModel.isApplePayAvailable {
                brandRow(badge: .applePay, title: "Apple Pay", action: onApplePaySelected)
            }
            ForEach(viewModel.savedCards) { card in
                brandRow(
                    badge: .cardBrand(for: card.brand?.displayName),
                    title: "\(card.brand?.displayName ?? "Card") ****\(card.lastFour ?? "")",
                    action: { onSavedCardSelected(card) }
                )
            }
            WalletAddCell(title: "Add A Debit Card") { onAddCardTapped() }
        }
    }

    // MARK: - Rows

    private var walletRow: some View {
        Button(action: onWalletSelected) {
            WalletCellContainer {
                WalletPaymentRowContent(
                    icon: Image.walletTab.renderingMode(.template),
                    title: "Arvo Wallet",
                    trailing: "Balance: " + viewModel.walletBalanceDisplay
                )
            }
        }
        .buttonStyle(.plain)
    }

    private var wireRow: some View {
        Button(action: onWireSelected) {
            WalletCellContainer {
                WalletPaymentRowContent(
                    icon: Image.bankAccount.renderingMode(.template),
                    title: "Wire Transfer"
                )
            }
        }
        .buttonStyle(.plain)
    }

    private func brandRow(badge: Image, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            WalletCellContainer {
                WalletBrandedRowContent(badge: badge, title: title)
            }
        }
        .buttonStyle(.plain)
    }

    private func sectionHeader(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title.uppercased())
                .font(.blinkerSemiBold(size: 14))
                .foregroundColor(.sand2)
            HStack(spacing: 4) {
                Text(subtitle)
                    .font(.blinker(size: 12))
                    .foregroundColor(.textDarkBrownGray)
                ConvenienceFeeInfoButton(activeInfoDrawer: $activeInfoDrawer)
                Spacer(minLength: 0)
            }
        }
    }
}
