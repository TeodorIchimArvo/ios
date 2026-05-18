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

    @Environment(\.dismiss) private var dismiss

    @ObservedObject private var repository: Repository

    /// Owned here (not inside AddCardView) so `prepare()` can fire on sheet
    /// open — the customer profile fetch + Tap SDK config dict are ready
    /// before the user taps "+ Add A Debit Card", and the WKWebView starts
    /// loading earlier than it would otherwise.
    @StateObject private var addCardViewModel = AddCardViewModel()

    @State private var step: Step = .manage

    private let onBankSaved: ((String) -> Void)?
    private let onCardSaved: ((String) -> Void)?

    init(
        repository: Repository,
        onBankSaved: ((String) -> Void)? = nil,
        onCardSaved: ((String) -> Void)? = nil
    ) {
        self.repository = repository
        self.onBankSaved = onBankSaved
        self.onCardSaved = onCardSaved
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
                AddCardView(viewModel: addCardViewModel, onBack: { step = .manage })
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
            // The Manage flow dismisses the whole sheet on successful save —
            // previously AddCardView did this via `@Environment(\.dismiss)`,
            // now the responsibility lives in the parent sheet so the view
            // stays free of flow-specific logic.
            guard savedCard != nil else { return }
            dismiss()
        }
    }
}
