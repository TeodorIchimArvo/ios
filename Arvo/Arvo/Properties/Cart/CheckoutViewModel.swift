//
//  CheckoutViewModel.swift
//  Arvo
//
//  Owns the reserved order, payment-method selection, rewards toggle, and
//  reservation countdown for the checkout sheet. Mirrors `DepositViewModel`
//  in structure — submit dispatches `MakeCheckoutUseCase` and publishes the
//  resulting `CheckoutOutcome` for the sheet's router to consume.
//

import Foundation
import CommonDomain
import PaymentsDomain
import PaymentsInfrastructure

@MainActor
final class CheckoutViewModel: ObservableObject {

    // MARK: - Order

    @Published private(set) var order: Order?
    @Published var isLoadingOrder: Bool = false

    // MARK: - Cards & balances

    @Published var savedCards: [SavedCard] = []
    @Published var isLoadingCards: Bool = false
    @Published private(set) var walletBalance: Amount?
    @Published private(set) var rewardsBalance: Amount?

    // MARK: - User input

    @Published var selection: CheckoutMethodSelection?
    @Published var applyRewards: Bool = false

    // MARK: - Submit lifecycle

    @Published var isSubmitting: Bool = false
    @Published var errorMessage: String?
    @Published var outcome: CheckoutOutcome?

    /// Principal actually put into properties — the pre-rewards cart total.
    /// Excludes the convenience fee (not invested) and is independent of how
    /// the payable was funded, so the success screen never double-counts the
    /// fee. Derived, so there is no temporal coupling with `submit()`.
    var investedAmount: Amount { cartTotal }

    // MARK: - Reservation countdown

    @Published private(set) var secondsRemaining: Int = 0
    @Published private(set) var didExpire: Bool = false

    let coordinator: TapCardSwiftUICoordinator
    let isApplePayAvailable: Bool

    /// Pre-rewards cart total, supplied by the parent. Used as the basis for
    /// fee and rewards math before the order is reserved.
    let cartTotal: Amount

    // MARK: - Derived UI state

    /// Convenience fee applies to card and Apple Pay selections only.
    var hasConvenienceFee: Bool {
        switch selection {
        case .savedCard, .newCard, .newCardWithToken, .applePay:
            return true
        case .wallet, .wire, .none:
            return false
        }
    }

    var convenienceFee: Amount {
        hasConvenienceFee
            ? CheckoutFeeCalculator.fee(for: cartTotal)
            : Amount(minorUnits: 0, currency: cartTotal.currency)
    }

    /// Rewards deduction capped at the gross-total-after-fee. Never makes the
    /// payable total go negative.
    var rewardsDeduction: Amount {
        guard applyRewards, let rewards = rewardsBalance else {
            return Amount(minorUnits: 0, currency: cartTotal.currency)
        }
        let cap = cartTotal.minorUnits + convenienceFee.minorUnits
        return Amount(minorUnits: min(rewards.minorUnits, cap), currency: cartTotal.currency)
    }

    /// Final amount under the Pay button.
    var payableTotal: Amount {
        let minor = cartTotal.minorUnits + convenienceFee.minorUnits - rewardsDeduction.minorUnits
        return Amount(minorUnits: max(0, minor), currency: cartTotal.currency)
    }

    var payableTotalDisplay: String { AmountFormatter.major(payableTotal) }
    var cartTotalDisplay: String { AmountFormatter.major(cartTotal) }
    var convenienceFeeDisplay: String { AmountFormatter.major(convenienceFee) }
    var rewardsDeductionDisplay: String { AmountFormatter.major(rewardsDeduction) }
    var walletBalanceDisplay: String { walletBalance.map(AmountFormatter.major) ?? "—" }
    var rewardsBalanceDisplay: String { rewardsBalance.map(AmountFormatter.major) ?? "—" }

    var isFormValid: Bool {
        selection != nil && !didExpire && order != nil && !isSubmitting
    }

    /// Pill copy: "10 min left" / "42 sec left" / "Expired".
    var countdownDisplay: String {
        ReservationCountdown.displayText(secondsRemaining: secondsRemaining)
    }

    // MARK: - Dependencies

    private let createOrderUseCase: CreateOrderUseCase
    private let cancelOrderUseCase: CancelOrderUseCase
    private let checkoutUseCase: MakeCheckoutUseCase
    private let listCardsUseCase: ListSavedCardsUseCase
    private let balanceProvider: WalletBalanceProvider
    private let tokenizer: CardTokenizationGateway
    private let countdown = ReservationCountdown()
    private var cancelOrderTask: Task<Void, Never>?
    private var didCancelOrder: Bool = false

    init(
        cartTotal: Amount,
        createOrderUseCase: CreateOrderUseCase,
        cancelOrderUseCase: CancelOrderUseCase,
        checkoutUseCase: MakeCheckoutUseCase,
        listCardsUseCase: ListSavedCardsUseCase,
        balanceProvider: WalletBalanceProvider,
        tokenizer: CardTokenizationGateway,
        isApplePayAvailable: Bool,
        coordinator: TapCardSwiftUICoordinator
    ) {
        self.cartTotal = cartTotal
        self.createOrderUseCase = createOrderUseCase
        self.cancelOrderUseCase = cancelOrderUseCase
        self.checkoutUseCase = checkoutUseCase
        self.listCardsUseCase = listCardsUseCase
        self.balanceProvider = balanceProvider
        self.tokenizer = tokenizer
        self.isApplePayAvailable = isApplePayAvailable
        self.coordinator = coordinator
    }

    convenience init(cartTotal: Amount, composition: PaymentsComposition = .shared) {
        let coordinator = TapCardSwiftUICoordinator()
        let bundle = composition.makeCheckoutUseCase(coordinator: coordinator)
        self.init(
            cartTotal: cartTotal,
            createOrderUseCase: composition.createOrderUseCase(),
            cancelOrderUseCase: composition.cancelOrderUseCase(),
            checkoutUseCase: bundle.useCase,
            listCardsUseCase: composition.listSavedCardsUseCase(),
            balanceProvider: composition.walletBalanceProviderInstance(),
            tokenizer: bundle.tokenizer,
            isApplePayAvailable: composition.isApplePayAvailable,
            coordinator: coordinator
        )
    }

    // MARK: - Lifecycle

    /// Reserves the order and loads cards + balances in parallel. Called from
    /// the sheet's `.task` modifier.
    func start() async {
        async let orderTask: Void = loadOrder()
        async let cardsTask: Void = loadSavedCards()
        async let balancesTask: Void = loadBalances()
        _ = await (orderTask, cardsTask, balancesTask)
    }

    private func loadOrder() async {
        guard order == nil else { return }
        isLoadingOrder = true
        do {
            let created = try await createOrderUseCase.execute()
            order = created
            startCountdown(expiresAt: created.expiresAt)
        } catch let error as CheckoutError {
            errorMessage = present(error: error)
        } catch let error as PaymentError {
            errorMessage = present(error: .payment(error))
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoadingOrder = false
    }

    func loadSavedCards() async {
        isLoadingCards = true
        do {
            savedCards = try await listCardsUseCase.execute()
        } catch {
            // Non-fatal — picker still works without saved cards. Surface in
            // DEBUG so a systematic load failure isn't invisible during dev.
            #if DEBUG
            print("[Checkout] loadSavedCards failed: \(error)")
            #endif
        }
        isLoadingCards = false
    }

    private func loadBalances() async {
        async let wallet = loadBalance { try await self.balanceProvider.walletBalance() }
        async let rewards = loadBalance { try await self.balanceProvider.rewardsBalance() }
        walletBalance = await wallet
        rewardsBalance = await rewards
    }

    /// Non-fatal — rows fall back to "—" on failure. Logged in DEBUG so a
    /// systematic balance-load failure isn't invisible during dev.
    private func loadBalance(_ load: () async throws -> Amount?) async -> Amount? {
        do {
            return try await load()
        } catch {
            #if DEBUG
            print("[Checkout] loadBalances failed: \(error)")
            #endif
            return nil
        }
    }

    /// Releases the reserved order when the user dismisses the sheet before
    /// paying or when the reservation expires. The call sites are SwiftUI
    /// lifecycle hooks (`onDisappear`, the expiry `onChange`) which can't
    /// `await`, so the network release runs in a tracked `Task` owned by the
    /// view model — not detached, and its failure is surfaced, not swallowed.
    ///
    /// Dismissing the sheet deallocates this view model, but the release must
    /// still complete. This is an *unstructured* `Task` (no parent → no
    /// cancellation propagation), nothing calls `.cancel()` on it, and
    /// dropping the handle on deinit does not cancel it. The capture list is
    /// load-bearing: it captures `cancelOrderUseCase`, never `self`, so the
    /// task outlives the view model. Do not change it to `[weak self]` — that
    /// would silently break reservation cleanup on swipe-dismiss.
    func cancelOrder() {
        countdown.cancel()
        guard !didCancelOrder, let id = order?.id else { return }
        didCancelOrder = true
        cancelOrderTask = Task { [cancelOrderUseCase] in
            do {
                try await cancelOrderUseCase.execute(orderId: id)
            } catch {
                // A systematically failing cancel leaks reservations — make
                // it visible in dev rather than discarding it silently.
                #if DEBUG
                print("[Checkout] cancelOrder failed for \(id): \(error)")
                #endif
            }
        }
    }

    /// Flushes any in-flight `tokenize()` continuation so a dismissed card
    /// form doesn't leave the gateway wedged for the session.
    func cancel() {
        tokenizer.cancel()
    }

    // MARK: - Countdown

    private func startCountdown(expiresAt: Date?) {
        guard let expiresAt else { return }
        countdown.start(
            expiresAt: expiresAt,
            onTick: { [weak self] remaining in self?.secondsRemaining = remaining },
            onExpire: { [weak self] in
                self?.secondsRemaining = 0
                self?.didExpire = true
            }
        )
    }

    // MARK: - Submit

    func submit() async {
        errorMessage = nil
        guard let order, !didExpire else {
            errorMessage = present(error: .orderExpired)
            return
        }
        guard let selection else {
            errorMessage = "Please select a payment method"
            return
        }
        guard !isSubmitting else { return }
        isSubmitting = true
        do {
            outcome = try await checkoutUseCase.execute(
                orderId: order.id,
                amount: payableTotal,
                selection: selection,
                applyRewards: applyRewards
            )
            // Order moved to terminal state — no need to cancel on dismiss.
            didCancelOrder = true
            countdown.cancel()
        } catch let error as CheckoutError {
            errorMessage = present(error: error)
        } catch let error as PaymentError {
            errorMessage = present(error: .payment(error))
        } catch {
            errorMessage = error.localizedDescription
        }
        isSubmitting = false
    }

    private func present(error: CheckoutError) -> String {
        switch error {
        case .orderExpired: return "Reservation expired. Please try again."
        case .payment(let payment): return present(payment: payment)
        }
    }

    private func present(payment: PaymentError) -> String {
        switch payment {
        case .tokenizationFailed(let message): return "Card form error: \(message)"
        case .cardEntryCancelled: return "Card entry was cancelled."
        case .applePayUnavailable: return "Apple Pay is not available on this device."
        case .applePayCancelled: return "Apple Pay was cancelled."
        case .threeDSCancelled: return "3D Secure verification was cancelled."
        case .verificationTimedOut: return "Verification timed out. Try again."
        case .verificationFailed: return "Payment failed. Please try a different method."
        case .network(let message): return "Network error: \(message)"
        case .unsupported, .unknown:
            return "Could not complete checkout. Please try again."
        }
    }

}
