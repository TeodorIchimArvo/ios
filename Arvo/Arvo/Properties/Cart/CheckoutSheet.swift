//
//  CheckoutSheet.swift
//  Arvo
//
//  Sheet-local router for the checkout flow. Swaps its body between the
//  entry step (total + payment-method picker), the choose-payment screen,
//  the add-card form, wire instructions, success, and the expired-reservation
//  terminal — all without nesting sheets. Mirrors `DepositSheet`.
//

import DesignSystem
import CommonDomain
import PaymentsDomain
import PaymentsInfrastructure
import SwiftUI

struct CheckoutSheet: View {
    enum Step: Hashable {
        case checkout
        case choosePayment
        case addCard
        case wireInstructions(WireInstructions)
        case success(Amount)
        case expired
    }

    @StateObject private var viewModel: CheckoutViewModel
    @StateObject private var newCardViewModel = CheckoutNewCardViewModel()
    @State private var step: Step = .checkout
    @State private var didClearCart = false

    /// Called on user-cancel (sheet swipe / explicit close) *before* the
    /// order reaches a terminal state. Does NOT clear the cart — the user
    /// might return.
    var onDismiss: () -> Void
    /// Called once the order is committed (paid, or wire instructions
    /// issued). Clears the cart eagerly so the items can't be paid for a
    /// second time if the user swipe-dismisses the success screen instead
    /// of tapping the explicit CTA.
    var onCheckoutCompleted: () -> Void
    /// Called when the user taps "View Portfolio →" after a completed
    /// checkout. Caller should dismiss the sheet, switch to the portfolio
    /// tab, and pop the navigation stack. The cart was already cleared via
    /// `onCheckoutCompleted`.
    var onViewPortfolio: () -> Void

    init(
        cartTotal: Amount,
        onDismiss: @escaping () -> Void,
        onCheckoutCompleted: @escaping () -> Void,
        onViewPortfolio: @escaping () -> Void
    ) {
        self.onDismiss = onDismiss
        self.onCheckoutCompleted = onCheckoutCompleted
        self.onViewPortfolio = onViewPortfolio
        _viewModel = StateObject(wrappedValue: CheckoutViewModel(cartTotal: cartTotal))
    }

    var body: some View {
        Group {
            switch step {
            case .checkout:
                CheckoutEntryView(
                    viewModel: viewModel,
                    onSelectPayment: { step = .choosePayment }
                )
            case .choosePayment:
                ChoosePaymentMethodView(
                    viewModel: viewModel,
                    onBack: { step = .checkout },
                    onWalletSelected: { selectAndReturn(.wallet) },
                    onWireSelected: { selectAndReturn(.wire) },
                    onSavedCardSelected: { card in selectAndReturn(.savedCard(id: card.id)) },
                    onApplePaySelected: { selectAndReturn(.applePay) },
                    onAddCardTapped: { prepareAddCardStep() }
                )
            case .addCard:
                AddCardView(
                    viewModel: newCardViewModel,
                    onBack: { step = .choosePayment }
                )
            case .wireInstructions(let instructions):
                WireInstructionsView(
                    instructions: instructions,
                    onClose: onDismiss
                )
            case .success(let invested):
                CheckoutSuccessView(
                    investedAmount: invested,
                    onViewPortfolio: onViewPortfolio
                )
            case .expired:
                ReservationExpiredView(onClose: onDismiss)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: step)
        .task { await viewModel.start() }
        .onChange(of: viewModel.outcome) { _, outcome in
            handleOutcome(outcome)
        }
        .onChange(of: newCardViewModel.tokenized) { _, tokenized in
            handleNewCardTokenized(tokenized)
        }
        .onChange(of: viewModel.didExpire) { _, expired in
            if expired {
                viewModel.cancelOrder()
                step = .expired
            }
        }
        .onDisappear {
            viewModel.cancelOrder()
            viewModel.cancel()
        }
    }

    // MARK: - Step transitions

    private func selectAndReturn(_ selection: CheckoutMethodSelection) {
        viewModel.selection = selection
        step = .checkout
    }

    private func prepareAddCardStep() {
        viewModel.errorMessage = nil
        newCardViewModel.setAmount(viewModel.payableTotal)
        step = .addCard
    }

    private func handleNewCardTokenized(_ tokenized: TokenizedCard?) {
        guard let tokenized else { return }
        viewModel.selection = .newCardWithToken(
            token: tokenized.token,
            brand: tokenized.brand,
            lastFour: tokenized.lastFour,
            saveForLater: newCardViewModel.saveForLater
        )
        step = .checkout
    }

    /// The order is committed once it reaches `.completed` or
    /// `.wireInstructionsIssued`. Clear the cart immediately (idempotently)
    /// so swipe-dismiss of the terminal screen can't leave re-payable items.
    private func clearCartOnce() {
        guard !didClearCart else { return }
        didClearCart = true
        onCheckoutCompleted()
    }

    private func handleOutcome(_ outcome: CheckoutOutcome?) {
        guard let outcome else { return }
        switch outcome {
        case .completed:
            clearCartOnce()
            step = .success(viewModel.investedAmount)
        case .wireInstructionsIssued(let instructions, _):
            clearCartOnce()
            step = .wireInstructions(instructions)
        case .threeDSRequired:
            // 3DS is resolved inside the use case; result delivered through
            // the same outcome publisher as `.completed`. Unreachable here.
            break
        }
    }
}
