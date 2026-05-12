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
    private let applePayGateway: PassKitApplePayGateway
    private let presenter: ASWebAuthThreeDSChallengePresenter
    private let idempotency: IdempotencyKeyGenerator

    private init() {
        let configuration = TapPaymentsConfig.resolve()
        self.configuration = configuration
        let client = DefaultNetworkClient.shared
        self.savedCardRepository = NetworkSavedCardRepository(client: client)
        self.depositRepository = NetworkDepositRepository(client: client)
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

    func addSavedCardUseCase(coordinator: TapCardSwiftUICoordinator) -> AddSavedCardUseCase {
        DefaultAddSavedCardUseCase(
            tokenizer: TapCardTokenizationGateway(coordinator: coordinator),
            repository: savedCardRepository,
            presenter: presenter,
            pollVerification: DefaultPollSavedCardVerificationUseCase(repository: savedCardRepository)
        )
    }

    func makeDepositUseCase(coordinator: TapCardSwiftUICoordinator) -> MakeDepositUseCase {
        let cardTokenizer = TapCardTokenizationGateway(coordinator: coordinator)
        let provider = DefaultPaymentSourceProvider(cardTokenizer: cardTokenizer, applePayTokenizer: applePayGateway)
        return DefaultMakeDepositUseCase(
            sourceProvider: provider,
            repository: depositRepository,
            presenter: presenter,
            idempotency: idempotency
        )
    }

    var isApplePayAvailable: Bool {
        applePayGateway.isAvailable
    }
}
