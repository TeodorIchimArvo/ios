//
//  DepositSheet.swift
//  Arvo
//
//  Sheet-local router that swaps its body between the deposit amount form,
//  the payment-method picker, add-card / add-bank sub-flows, and the
//  pay-with-new-card form — all without nesting sheets. Mirrors
//  ManageCardsAndBanksSheet.
//

import DesignSystem
import CommonDomain
import PaymentsDomain
import PaymentsInfrastructure
import SwiftUI

struct DepositSheet: View {
    enum Step: Hashable {
        case amount
        case choosePayment
        case addCard
        case wireInstructions(WireInstructions)
        case success(depositedAmount: Double, newBalance: Double)
    }

    @StateObject private var viewModel = DepositViewModel()
    /// Drives the Tap card form during the deposit's `.addCard` step. Hosts
    /// its own `MakeDepositUseCase` (rather than calling `AddSavedCardUseCase`
    /// first and then depositing), so adding-a-card-and-paying is a single
    /// backend round-trip with `saveForLater` honored by the use case.
    @StateObject private var depositCardFormViewModel = DepositNewCardViewModel()

    @State private var step: Step = .amount

    /// Mock current wallet balance. WalletView still hardcodes 10_000; once a
    /// balance repository is wired this should read from there.
    private let currentBalance: Double = 0

    var onDismiss: () -> Void
    /// Tapped from the post-deposit success step. Expected to dismiss the
    /// sheet and switch the app to the properties tab.
    var onExploreProperties: () -> Void
    /// Fired once when a deposit actually completes (reaches the success
    /// step) — not on cancel/back/plain dismiss. The wallet uses this to
    /// reload its transactions.
    var onDepositCompleted: () -> Void = {}

    var body: some View {
        Group {
            switch step {
            case .amount:
                DepositAmountView(
                    viewModel: viewModel,
                    currentBalance: currentBalance,
                    onSelectPayment: { step = .choosePayment }
                )
            case .choosePayment:
                ChoosePaymentView(
                    onBack: { step = .amount },
                    onCardSelected: { card in
                        viewModel.selection = .savedCard(id: card.id)
                        step = .amount
                    },
                    onApplePaySelected: {
                        viewModel.selection = .applePay
                        step = .amount
                    },
                    onWireSelected: {
                        viewModel.selection = .wire
                        step = .amount
                    },
                    onAddCardTapped: { prepareAddCardStep() }
                )
            case .addCard:
                AddCardView(
                    viewModel: depositCardFormViewModel,
                    onBack: { step = .choosePayment }
                )
            case .wireInstructions(let instructions):
                WireInstructionsView(
                    instructions: instructions,
                    onClose: { onDismiss() }
                )
            case .success(let depositedAmount, let newBalance):
                DepositSuccessView(
                    depositedAmount: depositedAmount,
                    newBalance: newBalance,
                    onExploreProperties: onExploreProperties
                )
            }
        }
        .animation(.easeInOut(duration: 0.25), value: step)
        .task {
            await viewModel.loadSavedCards()
        }
        .onChange(of: viewModel.outcome) { _, outcome in
            handleOutcome(outcome)
        }
        .onChange(of: depositCardFormViewModel.tokenized) { _, tokenized in
            handleNewCardTokenized(tokenized)
        }
    }

    // MARK: - Step transitions

    /// Seeds the deposit-card-form VM with the current total (so the Tap
    /// form displays it) and steps to `.addCard`. Amount-zero is allowed —
    /// the user can add a card first, then enter the amount; the Amount
    /// step's submit button stays disabled until the amount is positive.
    /// The Tap form's `scope: "Token"` doesn't charge anything during
    /// tokenization, so the amount on the SDK config is informational only.
    private func prepareAddCardStep() {
        viewModel.errorMessage = nil
        depositCardFormViewModel.setAmount(viewModel.totalCharge)
        step = .addCard
    }

    private func handleNewCardTokenized(_ tokenized: TokenizedCard?) {
        guard let tokenized else { return }
        viewModel.selection = .newCardWithToken(
            token: tokenized.token,
            brand: tokenized.brand,
            lastFour: tokenized.lastFour,
            saveForLater: depositCardFormViewModel.saveForLater
        )
        step = .amount
    }

    private func handleOutcome(_ outcome: DepositOutcome?) {
        guard let outcome else { return }
        switch outcome {
        case .completed:
            let deposited = viewModel.depositedAmount
            let newBalance = currentBalance + deposited
            step = .success(depositedAmount: deposited, newBalance: newBalance)
            onDepositCompleted()
        case .wireInstructionsIssued(let instructions):
            step = .wireInstructions(instructions)
        case .threeDSRequired:
            // 3DS is presented inside the use case; the result is delivered
            // through the same outcome publisher as `.completed` /
            // `.wireInstructionsIssued`, so this case is unreachable.
            break
        }
    }
}
