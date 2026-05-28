//
//  ManageCardsAndBanksSheet.swift
//  Arvo
//
//  Sheet-local router that swaps its body between ManageCardsAndBanksView,
//  AddCardView, and AddBankAccountView in place. Mirrors PaymentMethodSheet
//  but is dedicated to the wallet's "Manage Debit Cards & Banks" entry.
//

import SwiftUI

struct ManageCardsAndBanksSheet<Repository: WalletRepositoryProtocol>: View {
    enum Step: Hashable {
        case manage
        case addCard
        case addBank
    }

    @ObservedObject private var repository: Repository

    /// Owned here (not inside AddCardView) so `prepare()` can fire on sheet
    /// open — the customer profile fetch + Tap SDK config dict are ready
    /// before the user taps "+ Add A Debit Card", and the WKWebView starts
    /// loading earlier than it would otherwise. The VM fires its own
    /// success/failure toast through `ToastPresenter.shared`; the sheet
    /// only watches `savedCard`/`errorMessage` to know when to dismiss.
    @StateObject private var addCardViewModel = AddCardViewModel()

    @State private var step: Step = .manage

    private let onBankSaved: ((String) -> Void)?
    /// Fired after a card is saved successfully — the parent dismisses the
    /// sheet. No payload: the success toast is emitted by `AddCardViewModel`.
    private let onCardSaved: (() -> Void)?
    /// Fired after a card save fails — the parent dismisses the sheet. No
    /// payload: the failure toast is emitted by `AddCardViewModel`.
    private let onCardFailed: (() -> Void)?

    init(
        repository: Repository,
        onBankSaved: ((String) -> Void)? = nil,
        onCardSaved: (() -> Void)? = nil,
        onCardFailed: (() -> Void)? = nil
    ) {
        self.repository = repository
        self.onBankSaved = onBankSaved
        self.onCardSaved = onCardSaved
        self.onCardFailed = onCardFailed
    }

    var body: some View {
        Group {
            switch step {
            case .manage:
                ManageCardsAndBanksView(
                    repository: repository,
                    onAddCardTapped: { step = .addCard },
                    onAddBankTapped: { step = .addBank }
                )
            case .addCard:
                // `suppressErrorAlert: true` so the in-place "Error" alert
                // never fires — the VM raises a failure toast and we
                // dismiss via `onCardFailed`.
                AddCardView(
                    viewModel: addCardViewModel,
                    onBack: { step = .manage },
                    suppressErrorAlert: true
                )
            case .addBank:
                AddBankAccountView(
                    onBack: { step = .manage },
                    onBankSaved: { bankName in
                        step = .manage
                        onBankSaved?(bankName)
                    }
                )
            }
        }
        .animation(.easeInOut(duration: 0.25), value: step)
        .task { await addCardViewModel.prepare() }
        .onChange(of: addCardViewModel.savedCard) { _, savedCard in
            guard savedCard != nil else { return }
            // Clear the success flag so re-entering the sheet starts clean,
            // then ask the parent to dismiss us.
            addCardViewModel.savedCard = nil
            onCardSaved?()
        }
        .onChange(of: addCardViewModel.errorMessage) { _, message in
            guard message != nil else { return }
            addCardViewModel.errorMessage = nil
            onCardFailed?()
        }
    }
}
