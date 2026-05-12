import Foundation
import Networking
import PaymentsDomain
import PaymentsInfrastructure

@MainActor
final class DepositViewModel: ObservableObject {
    @Published var savedCards: [SavedCard] = []
    @Published var selection: PaymentMethodSelection?
    @Published var isLoadingCards: Bool = false
    @Published var isSubmitting: Bool = false
    @Published var errorMessage: String?
    @Published var outcome: DepositOutcome?

    let coordinator: TapCardSwiftUICoordinator
    let isApplePayAvailable: Bool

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

    func submit(amountMinor: Int64) async {
        guard let selection, !isSubmitting else { return }
        isSubmitting = true
        errorMessage = nil
        let amount = DomainMoneyValue(minorAmount: amountMinor, currency: "AED")
        await runDeposit(amount: amount, selection: selection)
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

    private func runDeposit(amount: DomainMoneyValue, selection: PaymentMethodSelection) async {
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
