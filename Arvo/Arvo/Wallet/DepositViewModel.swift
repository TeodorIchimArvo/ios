import Foundation
import Networking
import PaymentsDomain
import PaymentsInfrastructure

@MainActor
final class DepositViewModel: ObservableObject {
    @Published var amount: String = ""
    @Published var savedCards: [SavedCard] = []
    @Published var selection: PaymentMethodSelection?
    @Published var isLoadingCards: Bool = false
    @Published var isSubmitting: Bool = false
    @Published var errorMessage: String?
    @Published var outcome: DepositOutcome?
    /// Wallet credit (entered AED) captured at submit-time, exposed for the
    /// success step. Stays whatever the last submission committed even if
    /// the user later edits `amount`.
    @Published private(set) var depositedAmount: Double = 0

    let coordinator: TapCardSwiftUICoordinator
    let isApplePayAvailable: Bool

    // MARK: - Amount math (derived from `amount` + `selection`)

    /// Entered amount parsed into the project-wide `Amount` value object.
    /// Always integer minor units — no `Double` precision drift for
    /// fractional inputs.
    var enteredAmount: Amount { DepositAmountMath.parse(amount) }

    /// Convenience fee applies to card payments only (saved card / new-card
    /// token). Apple Pay and wire transfers don't carry a platform fee.
    var hasConvenienceFee: Bool {
        switch selection {
        case .savedCard, .newCard, .newCardWithToken:
            return true
        case .applePay, .wire, .none:
            return false
        }
    }

    /// Convenience fee on the entered amount. Zero `Amount` (same currency)
    /// for non-card payment methods or empty input.
    var convenienceFee: Amount {
        hasConvenienceFee
            ? DepositAmountMath.fee(for: enteredAmount)
            : Amount(minorUnits: 0, currency: enteredAmount.currency)
    }

    /// Total charge sent to the backend (entered + fee for cards, just
    /// entered for Apple Pay / wire).
    var totalCharge: Amount {
        DepositAmountMath.total(forEntered: enteredAmount, includesFee: hasConvenienceFee)
    }

    /// Whole-major-unit display of the total charge, rounded half-up
    /// against the currency's precision. `Double` is used only at the
    /// `NumberFormatter` boundary; the underlying charge stays integer.
    var totalChargeDisplay: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: totalCharge.majorUnitsValue))
            ?? String(Int(totalCharge.majorUnitsValue))
    }

    var isFormValid: Bool { enteredAmount.minorUnits > 0 && selection != nil }

    /// Sanitizes user input (digits + at most one `.` + ≤ 2 decimals) and
    /// publishes the cleaned value to `amount`.
    func updateAmount(_ raw: String) {
        amount = Self.sanitizeAmount(raw)
    }

    /// Internal helper kept on the VM so the view doesn't carry input
    /// rules. Mirrors the AED `fils` convention (2 decimal places).
    private static func sanitizeAmount(_ input: String) -> String {
        let filtered = input.filter { "0123456789.".contains($0) }
        let components = filtered.components(separatedBy: ".")
        if components.count > 2 {
            return components[0] + "." + components[1]
        }
        if let decimalIndex = filtered.firstIndex(of: ".") {
            let decimalPart = filtered[filtered.index(after: decimalIndex)...]
            if decimalPart.count > 2 {
                let wholePart = filtered[..<filtered.index(after: decimalIndex)]
                let limitedDecimal = decimalPart.prefix(2)
                return String(wholePart) + String(limitedDecimal)
            }
        }
        return filtered
    }

    private let listUseCase: ListSavedCardsUseCase
    private let depositUseCase: MakeDepositUseCase
    private let tokenizer: CardTokenizationGateway

    init(
        listUseCase: ListSavedCardsUseCase,
        depositUseCase: MakeDepositUseCase,
        tokenizer: CardTokenizationGateway,
        isApplePayAvailable: Bool,
        coordinator: TapCardSwiftUICoordinator
    ) {
        self.listUseCase = listUseCase
        self.depositUseCase = depositUseCase
        self.tokenizer = tokenizer
        self.isApplePayAvailable = isApplePayAvailable
        self.coordinator = coordinator
    }

    convenience init(composition: PaymentsComposition = .shared) {
        let coordinator = TapCardSwiftUICoordinator()
        let bundle = composition.makeDepositUseCase(coordinator: coordinator)
        self.init(
            listUseCase: composition.listSavedCardsUseCase(),
            depositUseCase: bundle.useCase,
            tokenizer: bundle.tokenizer,
            isApplePayAvailable: composition.isApplePayAvailable,
            coordinator: coordinator
        )
    }

    /// Flushes any in-flight `tokenize()` continuation so a dismissed card
    /// form doesn't leave the gateway wedged for the session.
    func cancel() {
        tokenizer.cancel()
    }

    /// Validates the form (amount + selection), captures `depositedAmount`,
    /// and dispatches `MakeDepositUseCase`. Sets `errorMessage` on validation
    /// failure; no-ops if a submission is already in flight.
    func submit() async {
        errorMessage = nil
        guard enteredAmount.minorUnits > 0 else {
            errorMessage = "Please enter a valid amount"
            return
        }
        guard let selection else {
            errorMessage = "Please select a payment method"
            return
        }
        guard !isSubmitting else { return }
        depositedAmount = enteredAmount.majorUnitsValue
        isSubmitting = true
        await runDeposit(amount: totalCharge, selection: selection)
    }

    func loadSavedCards() async {
        isLoadingCards = true
        do {
            savedCards = try await listUseCase.execute()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoadingCards = false
    }

    private func runDeposit(amount: Amount, selection: PaymentMethodSelection) async {
        do {
            outcome = try await depositUseCase.execute(amount: amount, selection: selection)
        } catch let error as PaymentError {
            errorMessage = present(error: error)
        } catch {
            errorMessage = error.localizedDescription
        }
        isSubmitting = false
    }

    private func present(error: PaymentError) -> String {
        switch error {
        case .tokenizationFailed(let message): return "Card form error: \(message)"
        case .cardEntryCancelled: return "Card entry was cancelled."
        case .applePayUnavailable: return "Apple Pay is not available on this device."
        case .applePayCancelled: return "Apple Pay was cancelled."
        case .threeDSCancelled: return "3D Secure verification was cancelled."
        case .verificationTimedOut: return "Verification timed out. Try again."
        case .verificationFailed: return "Payment failed. Please try a different method."
        case .network(let message): return "Network error: \(message)"
        case .unsupported, .unknown:
            return "Could not complete deposit. Please try again."
        }
    }
}
