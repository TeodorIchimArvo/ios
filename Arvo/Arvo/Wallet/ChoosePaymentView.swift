//
//  ChoosePaymentView.swift
//  Arvo
//

import DesignSystem
import SwiftUI

struct ChoosePaymentView: View {
    @ObservedObject private var repository = WalletRepository.shared

    var onBack: () -> Void
    var onCardSelected: ((Card) -> Void)?
    var onApplePaySelected: (() -> Void)?
    var onWireSelected: (() -> Void)?
    var onAddCardTapped: (() -> Void)?

    private var isApplePayAvailable: Bool {
        PaymentsComposition.shared.isApplePayAvailable
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            recommendedSection
            alternativeSection
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.uiBackground)
    }

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 12) {
            CircledButton(type: .back) {
                onBack()
            }
            Text("Choose Payment Method")
                .font(.blinkerSemiBold(size: 24))
                .foregroundColor(.sand2)
            Spacer()
        }
        .padding(.bottom, 24)
    }

    // MARK: - Sections

    private var recommendedSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            WalletSectionHeader("Recommended Payment Methods")
            // Wire deposit body is `{ "method": "WIRE" }` — no bank account
            // id required — so the section is just the Wire cell.
            row(
                icon: Image.bankAccount.renderingMode(.template),
                title: "Wire Transfer",
                action: { onWireSelected?() }
            )
        }
    }

    private var alternativeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            WalletSectionHeader("Alternative Payment Methods")
            VStack(spacing: 8) {
                if isApplePayAvailable {
                    brandRow(
                        badge: .applePay,
                        title: "Apple Pay",
                        action: { onApplePaySelected?() }
                    )
                }
                ForEach(repository.cards) { card in
                    brandRow(
                        badge: .cardBrand(for: card.brand),
                        title: "\(card.brand ?? "Card") ****\(card.lastFour ?? "")",
                        action: { onCardSelected?(card) }
                    )
                }
            }
            WalletAddCell(title: "Add A Debit Card") { onAddCardTapped?() }
        }
    }

    // MARK: - Row builders

    private func row(
        icon: Image,
        title: String,
        trailing: String? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            WalletCellContainer {
                WalletPaymentRowContent(icon: icon, title: title, trailing: trailing)
            }
        }
        .buttonStyle(.plain)
    }

    private func brandRow(
        badge: Image,
        title: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            WalletCellContainer {
                WalletBrandedRowContent(badge: badge, title: title)
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview("Default") {
    ChoosePaymentView(onBack: {})
}

#Preview("With Selection Actions") {
    ChoosePaymentView(
        onBack: {},
        onCardSelected: { card in
            print("Selected card: \(card.displayName)")
        }
    )
}
