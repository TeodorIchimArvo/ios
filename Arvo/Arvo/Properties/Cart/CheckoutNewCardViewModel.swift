//
//  CheckoutNewCardViewModel.swift
//  Arvo
//
//  Drives the Tap card form in the checkout's `.addCard` step. Mirrors
//  `DepositNewCardViewModel`: tokenizes a card and publishes the resulting
//  `TokenizedCard` for the parent (`CheckoutSheet`) to wire into the
//  selection. The actual charge runs from `CheckoutViewModel.submit` after
//  the parent routes back to the entry step.
//

import Foundation
import CommonDomain
import PaymentsDomain
import PaymentsInfrastructure

@MainActor
final class CheckoutNewCardViewModel: ObservableObject, PayWithCardFormViewModel {
    @Published var formIsValid: Bool = false
    @Published var formHeight: CGFloat = 80
    @Published var isFormReady: Bool = false
    @Published var isSubmitting: Bool = false
    @Published var errorMessage: String?
    @Published var configDict: [String: Any]?
    @Published var tokenized: TokenizedCard?
    @Published var saveForLater: Bool = true

    // MARK: - PayWithCardFormViewModel

    var primaryActionTitle: String { "Continue" }
    var submittingActionTitle: String { "Tokenizing…" }
    var showSaveToggle: Bool { true }

    let coordinator: TapCardSwiftUICoordinator
    private let tokenizer: CardTokenizationGateway
    private let tapConfiguration: TapPaymentsConfiguration
    private let customerProvider: TapCustomerProfileProvider
    private(set) var amount: Amount = Amount(minorUnits: 0, currency: "AED")

    init(
        tokenizer: CardTokenizationGateway,
        tapConfiguration: TapPaymentsConfiguration,
        coordinator: TapCardSwiftUICoordinator = TapCardSwiftUICoordinator(),
        customerProvider: TapCustomerProfileProvider = .makeDefault()
    ) {
        self.tokenizer = tokenizer
        self.tapConfiguration = tapConfiguration
        self.coordinator = coordinator
        self.customerProvider = customerProvider
        wireCoordinator()
    }

    convenience init(composition: PaymentsComposition = .shared) {
        let coordinator = TapCardSwiftUICoordinator()
        let bundle = composition.makeCheckoutUseCase(coordinator: coordinator)
        self.init(
            tokenizer: bundle.tokenizer,
            tapConfiguration: composition.configuration,
            coordinator: coordinator
        )
    }

    /// Seeds the form with the order's current payable amount and forces
    /// `prepare()` to rebuild the Tap config dict on next call.
    func setAmount(_ amount: Amount) {
        self.amount = amount
        configDict = nil
        isFormReady = false
    }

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
        do {
            tokenized = try await tokenizer.tokenize()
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

    private static let formHeightBuffer: CGFloat = 16

    private func present(error: PaymentError) -> String {
        switch error {
        case .tokenizationFailed(let message): return "Card form error: \(message)"
        case .cardEntryCancelled: return "Card entry was cancelled."
        case .network(let message): return "Network error: \(message)"
        case .applePayUnavailable, .applePayCancelled, .threeDSCancelled,
             .verificationTimedOut, .verificationFailed,
             .unsupported, .unknown:
            return "Could not tokenize card. Please try again."
        }
    }
}
