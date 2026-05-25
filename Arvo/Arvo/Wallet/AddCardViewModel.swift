import Foundation
import CommonDomain
import PaymentsDomain
import PaymentsInfrastructure

@MainActor
final class AddCardViewModel: ObservableObject, PayWithCardFormViewModel {
    @Published var formIsValid: Bool = false
    /// Tap SDK iframe content height + a small visual buffer. The SDK
    /// reports the *exact* iframe content height (e.g. 64 / 70 / 87),
    /// but the wrapping WKWebView reserves a few extra points; without
    /// padding the bottom row of the input gets clipped.
    @Published var formHeight: CGFloat = 80
    @Published var isFormReady: Bool = false
    @Published var isSubmitting: Bool = false
    @Published var errorMessage: String?
    @Published var savedCard: SavedCard?
    @Published var configDict: [String: Any]?
    /// Satisfies `PayWithCardFormViewModel.saveForLater`. The Manage flow
    /// hides the toggle (`showSaveToggle = false`) and always saves, so this
    /// property is a no-op for AddCardViewModel itself.
    @Published var saveForLater: Bool = true

    // MARK: - PayWithCardFormViewModel

    var primaryActionTitle: String { "Add A Debit Card" }
    var submittingActionTitle: String { "Saving…" }
    var showSaveToggle: Bool { false }

    let coordinator: TapCardSwiftUICoordinator
    private let useCase: AddSavedCardUseCase
    private let tokenizer: CardTokenizationGateway
    private let tapConfiguration: TapPaymentsConfiguration
    private let walletRepository: WalletRepository
    private let customerProvider: TapCustomerProfileProvider
    private let amount: Amount

    init(
        useCase: AddSavedCardUseCase,
        tokenizer: CardTokenizationGateway,
        tapConfiguration: TapPaymentsConfiguration,
        walletRepository: WalletRepository,
        coordinator: TapCardSwiftUICoordinator = TapCardSwiftUICoordinator(),
        customerProvider: TapCustomerProfileProvider = .makeDefault(),
        amount: Amount = Amount(minorUnits: 100, currency: "AED")
    ) {
        self.coordinator = coordinator
        self.useCase = useCase
        self.tokenizer = tokenizer
        self.tapConfiguration = tapConfiguration
        self.walletRepository = walletRepository
        self.customerProvider = customerProvider
        self.amount = amount
        wireCoordinator()
    }

    convenience init(
        composition: PaymentsComposition = .shared,
        walletRepository: WalletRepository = .shared
    ) {
        let coordinator = TapCardSwiftUICoordinator()
        let bundle = composition.addSavedCardUseCase(coordinator: coordinator)
        self.init(
            useCase: bundle.useCase,
            tokenizer: bundle.tokenizer,
            tapConfiguration: composition.configuration,
            walletRepository: walletRepository,
            coordinator: coordinator
        )
    }

    /// Flushes any in-flight `tokenize()` continuation so a dismissed card
    /// form doesn't leave the gateway wedged for the session. Safe to call
    /// after a successful submit (no-op when nothing is pending).
    func cancel() {
        tokenizer.cancel()
    }

    func prepare() async {
        guard configDict == nil else { return }
        do {
            let profile = try await customerProvider.current()
            let locale = Locale.current.language.languageCode?.identifier ?? "en"
            configDict = TapCardConfigBuilder.build(
                configuration: tapConfiguration,
                customer: profile,
                amount: amount,
                locale: locale
            )
        } catch {
            errorMessage = "Could not load customer profile: \(error.localizedDescription)"
        }
    }

    func submit() async {
        guard formIsValid, !isSubmitting else { return }
        isSubmitting = true
        errorMessage = nil
        coordinator.generateToken()
        await runUseCase()
    }

    private func runUseCase() async {
        do {
            let card = try await useCase.execute()
            savedCard = card
            await walletRepository.loadCards()
        } catch let error as PaymentError {
            errorMessage = present(error: error)
        } catch {
            errorMessage = error.localizedDescription
        }
        isSubmitting = false
    }

    private func wireCoordinator() {
        coordinator.onReadyHandler = { [weak self] in
            Task { @MainActor [weak self] in self?.isFormReady = true }
        }
        coordinator.onValidityChange = { [weak self] valid in
            Task { @MainActor [weak self] in self?.formIsValid = valid }
        }
        coordinator.onHeightChange = { [weak self] height in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.formHeight = max(80, CGFloat(height) + Self.formHeightBuffer)
                // Card-iOS fires `onReady` only once per process; on a second
                // presentation we get height callbacks but never `onReady`,
                // leaving `isFormReady = false` forever. A positive height
                // proves the SDK has rendered the form, so treat it as ready.
                if !self.isFormReady, height > 0 {
                    self.isFormReady = true
                }
            }
        }
    }

    /// Extra points added on top of the SDK-reported height so the WKWebView
    /// doesn't clip the bottom of the form.
    private static let formHeightBuffer: CGFloat = 16

    private func present(error: PaymentError) -> String {
        switch error {
        case .tokenizationFailed(let message): return "Card form error: \(message)"
        case .cardEntryCancelled: return "Card entry was cancelled."
        case .threeDSCancelled: return "3D Secure verification was cancelled."
        case .verificationTimedOut: return "Card verification timed out. Try again."
        case .verificationFailed: return "Card verification failed. Please try a different card."
        case .network(let message): return "Network error: \(message)"
        case .applePayUnavailable, .applePayCancelled, .unsupported, .unknown:
            return "Could not save card. Please try again."
        }
    }
}
