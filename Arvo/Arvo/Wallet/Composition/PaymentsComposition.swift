import Foundation
import Networking
import PaymentsDomain
import PaymentsInfrastructure

/// Composition root for the wallet payment use cases. Builds the dependency
/// graph once per session and hands ready-to-use protocols to ViewModels.
@MainActor
final class PaymentsComposition {
    static let shared = PaymentsComposition()

    let configuration: TapPaymentsConfiguration
    private let savedCardRepository: SavedCardRepository
    private let depositRepository: DepositRepository
    private let checkoutRepository: CheckoutRepository
    private let walletTransactionRepository: WalletTransactionRepository
    private let walletBalanceProvider: WalletBalanceProvider
    private let applePayGateway: PassKitApplePayGateway
    private let presenter: ASWebAuthThreeDSChallengePresenter
    private let idempotency: IdempotencyKeyGenerator

    private init() {
        let configuration = TapPaymentsConfig.resolve()
        self.configuration = configuration
        let client = DefaultNetworkClient.shared
        self.savedCardRepository = NetworkSavedCardRepository(client: client)
        self.depositRepository = NetworkDepositRepository(client: client)
        #if DEBUG
        self.checkoutRepository = FeatureFlags.shared.useMockCheckout
            ? MockCheckoutRepository()
            : NetworkCheckoutRepository(client: client)
        #else
        self.checkoutRepository = NetworkCheckoutRepository(client: client)
        #endif
        self.walletTransactionRepository = NetworkWalletTransactionRepository(client: client)
        self.walletBalanceProvider = MockWalletBalanceProvider()
        self.applePayGateway = PassKitApplePayGateway(configuration: configuration)
        self.presenter = ASWebAuthThreeDSChallengePresenter(callbackURLScheme: configuration.threeDSCallbackURLScheme)
        self.idempotency = UUIDIdempotencyKeyGenerator()
    }

    // MARK: - Public factories consumed by ViewModels

    func listSavedCardsUseCase() -> ListSavedCardsUseCase {
        DefaultListSavedCardsUseCase(repository: savedCardRepository)
    }

    func deleteSavedCardUseCase() -> DeleteSavedCardUseCase {
        DefaultDeleteSavedCardUseCase(repository: savedCardRepository)
    }

    /// Returns the AddSavedCard use case together with the card tokenizer
    /// driving the supplied coordinator. Callers hold the tokenizer so they
    /// can invoke `cancel()` when the host view dismisses — otherwise an
    /// in-flight `tokenize()` continuation stays wedged for the session.
    func addSavedCardUseCase(
        coordinator: TapCardSwiftUICoordinator
    ) -> (useCase: AddSavedCardUseCase, tokenizer: CardTokenizationGateway) {
        let tokenizer = TapCardTokenizationGateway(coordinator: coordinator)
        let useCase = DefaultAddSavedCardUseCase(
            tokenizer: tokenizer,
            repository: savedCardRepository,
            presenter: presenter,
            pollVerification: DefaultPollSavedCardVerificationUseCase(repository: savedCardRepository)
        )
        return (useCase, tokenizer)
    }

    /// Returns the MakeDeposit use case together with the card tokenizer. The
    /// tokenizer is exposed for the same reason as `addSavedCardUseCase` —
    /// deposit flows that show a card form must call `cancel()` on dismissal.
    func makeDepositUseCase(
        coordinator: TapCardSwiftUICoordinator
    ) -> (useCase: MakeDepositUseCase, tokenizer: CardTokenizationGateway) {
        let tokenizer = TapCardTokenizationGateway(coordinator: coordinator)
        let provider = DefaultPaymentSourceProvider(cardTokenizer: tokenizer, applePayTokenizer: applePayGateway)
        let useCase = DefaultMakeDepositUseCase(
            sourceProvider: provider,
            repository: depositRepository,
            presenter: presenter,
            idempotency: idempotency
        )
        return (useCase, tokenizer)
    }

    /// Returns the MakeCheckout use case together with the card tokenizer.
    /// Mirrors `makeDepositUseCase` — the tokenizer is exposed so checkout
    /// flows that show a card form can call `cancel()` on dismissal.
    func makeCheckoutUseCase(
        coordinator: TapCardSwiftUICoordinator
    ) -> (useCase: MakeCheckoutUseCase, tokenizer: CardTokenizationGateway) {
        let tokenizer = TapCardTokenizationGateway(coordinator: coordinator)
        let provider = DefaultCheckoutSourceProvider(cardTokenizer: tokenizer, applePayTokenizer: applePayGateway)
        let useCase = DefaultMakeCheckoutUseCase(
            sourceProvider: provider,
            repository: checkoutRepository,
            presenter: presenter
        )
        return (useCase, tokenizer)
    }

    func createOrderUseCase() -> CreateOrderUseCase {
        DefaultCreateOrderUseCase(repository: checkoutRepository, idempotency: idempotency)
    }

    func cancelOrderUseCase() -> CancelOrderUseCase {
        DefaultCancelOrderUseCase(repository: checkoutRepository)
    }

    func listWalletTransactionsUseCase() -> ListWalletTransactionsUseCase {
        DefaultListWalletTransactionsUseCase(repository: walletTransactionRepository)
    }

    func walletBalanceProviderInstance() -> WalletBalanceProvider {
        walletBalanceProvider
    }

    var isApplePayAvailable: Bool {
        applePayGateway.isAvailable
    }
}
