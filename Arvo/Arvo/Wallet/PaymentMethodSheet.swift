//
//  PaymentMethodSheet.swift
//  Arvo
//
//  Sheet-local router that swaps its body between ChoosePaymentView,
//  AddCardView, and AddBankAccountView in place. Combined with
//  `.resizableSheet`, the surrounding sheet auto-resizes to the active
//  step's intrinsic content height — no inner NavigationStack needed.
//

import SwiftUI

struct PaymentMethodSheet: View {
    enum Step: Hashable {
        case choose
        case addCard
        case addBank
    }

    @State private var step: Step = .choose

    /// Owned here so the Tap SDK config + customer-profile fetch begin as
    /// soon as the deposit picker opens — by the time the user taps "Use a
    /// new card", the form is already prewarmed.
    @StateObject private var addCardViewModel = AddCardViewModel()

    var onCardSelected: ((Card) -> Void)?
    var onBankAccountSelected: ((BankAccount) -> Void)?
    var onApplePaySelected: (() -> Void)?
    var onWireSelected: (() -> Void)?

    var body: some View {
        Group {
            switch step {
            case .choose:
                ChoosePaymentView(
                    onCardSelected: onCardSelected,
                    onBankAccountSelected: onBankAccountSelected,
                    onApplePaySelected: onApplePaySelected,
                    onWireSelected: onWireSelected,
                    onAddCardTapped: { step = .addCard },
                    onAddBankTapped: { step = .addBank }
                )
            case .addCard:
                AddCardView(viewModel: addCardViewModel, onBack: { step = .choose })
            case .addBank:
                AddBankAccountView(onBack: { step = .choose })
            }
        }
        .animation(.easeInOut(duration: 0.25), value: step)
        .task { await addCardViewModel.prepare() }
    }
}
