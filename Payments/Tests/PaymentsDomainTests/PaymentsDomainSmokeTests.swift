import CommonDomain
import XCTest
@testable import PaymentsDomain

// MARK: - Mocks

final class StubCardTokenizer: CardTokenizationGateway, @unchecked Sendable {
    var stubbed: Result<TokenizedCard, Error> = .success(
        TokenizedCard(token: CardToken(raw: "tok_TEST"), brand: nil, lastFour: nil)
    )
    var calls = 0
    func tokenize() async throws -> TokenizedCard {
        calls += 1
        return try stubbed.get()
    }
    func cancel() {}
}

final class StubApplePayTokenizer: ApplePayTokenizationGateway, @unchecked Sendable {
    var available = true
    var stubbed: Result<ApplePayTokenData, Error> = .success(ApplePayTokenData(json: "{}"))
    var amounts: [Amount] = []
    var isAvailable: Bool { available }
    func authorize(amount: Amount) async throws -> ApplePayTokenData {
        amounts.append(amount)
        return try stubbed.get()
    }
}

final class StubSavedCardRepository: SavedCardRepository, @unchecked Sendable {
    var listResult: [SavedCard] = []
    var createResult: SavedCardCreationReceipt = SavedCardCreationReceipt(resourceId: UUID(), redirectUrl: nil, verifyId: "verify-1")
    var getResult: SavedCard?
    var lastDeletedId: UUID?

    func list() async throws -> [SavedCard] { listResult }
    func create(tokenId: CardToken) async throws -> SavedCardCreationReceipt { createResult }
    func get(id: UUID?, verifyId: String?, cardId: String?) async throws -> SavedCard {
        guard let getResult else { throw PaymentError.unknown(message: "no stub") }
        return getResult
    }
    func delete(id: UUID) async throws { lastDeletedId = id }
}

final class StubDepositRepository: DepositRepository, @unchecked Sendable {
    var lastSource: PaymentSource?
    var lastIdempotencyKey: IdempotencyKey?
    var createResult: DepositCreationResult = .psp(resourceId: UUID(), redirectUrl: nil)
    var snapshotResult: DepositSnapshot = DepositSnapshot(id: UUID(), state: .completed)

    func create(idempotencyKey: IdempotencyKey, amount: Amount, source: PaymentSource) async throws -> DepositCreationResult {
        lastIdempotencyKey = idempotencyKey
        lastSource = source
        return createResult
    }

    func snapshot(id: UUID?, chargeId: String?) async throws -> DepositSnapshot { snapshotResult }
}

final class StubThreeDSPresenter: ThreeDSChallengePresenter, @unchecked Sendable {
    var presentations: [ThreeDSChallenge] = []
    var stubbed: Result<Void, Error> = .success(())
    func present(challenge: ThreeDSChallenge) async throws {
        presentations.append(challenge)
        try stubbed.get()
    }
}

final class StubPollVerification: PollSavedCardVerificationUseCase, @unchecked Sendable {
    var calls: [String] = []
    var stubbed: SavedCard?
    func execute(verifyId: String) async throws -> SavedCard {
        calls.append(verifyId)
        guard let stubbed else { throw PaymentError.verificationTimedOut }
        return stubbed
    }
}

final class StubIdempotency: IdempotencyKeyGenerator {
    let key: IdempotencyKey
    init(key: IdempotencyKey = IdempotencyKey(raw: "fixed-key")) { self.key = key }
    func newKey() -> IdempotencyKey { key }
}

final class StubSourceProvider: PaymentSourceProvider, @unchecked Sendable {
    var stubbed: PaymentSource = .savedCard(id: UUID())
    var lastSelection: PaymentMethodSelection?
    func obtain(selection: PaymentMethodSelection, amount: Amount) async throws -> PaymentSource {
        lastSelection = selection
        return stubbed
    }
}

// MARK: - AddSavedCardUseCase

final class AddSavedCardUseCaseTests: XCTestCase {
    func test_execute_skipsThreeDS_whenNoRedirectUrl() async throws {
        let tokenizer = StubCardTokenizer()
        let repository = StubSavedCardRepository()
        let activeCard = SavedCard(id: UUID(), state: .active, brand: .visa, lastFour: "4242", expMonth: 1, expYear: 30, createdAt: Date())
        repository.createResult = SavedCardCreationReceipt(resourceId: activeCard.id, redirectUrl: nil, verifyId: "verify-x")
        repository.getResult = activeCard
        let presenter = StubThreeDSPresenter()
        let poll = StubPollVerification()

        let useCase = DefaultAddSavedCardUseCase(
            tokenizer: tokenizer,
            repository: repository,
            presenter: presenter,
            pollVerification: poll
        )

        let result = try await useCase.execute()
        XCTAssertEqual(tokenizer.calls, 1)
        XCTAssertEqual(presenter.presentations.count, 0)
        XCTAssertEqual(result.id, activeCard.id)
    }

    func test_execute_runsThreeDS_whenRedirectUrlPresent() async throws {
        let tokenizer = StubCardTokenizer()
        let repository = StubSavedCardRepository()
        let id = UUID()
        let url = URL(string: "https://example.com/3ds")!
        repository.createResult = SavedCardCreationReceipt(resourceId: id, redirectUrl: url, verifyId: "verify-y")
        let presenter = StubThreeDSPresenter()
        let poll = StubPollVerification()
        let activeCard = SavedCard(id: id, state: .active, brand: .visa, lastFour: "4242", expMonth: 1, expYear: 30, createdAt: Date())
        poll.stubbed = activeCard

        let useCase = DefaultAddSavedCardUseCase(
            tokenizer: tokenizer,
            repository: repository,
            presenter: presenter,
            pollVerification: poll
        )

        let result = try await useCase.execute()
        XCTAssertEqual(presenter.presentations.count, 1)
        XCTAssertEqual(presenter.presentations.first?.redirectUrl, url)
        XCTAssertEqual(poll.calls, ["verify-y"])
        XCTAssertEqual(result.state, .active)
    }

    func test_execute_propagatesTokenizationFailure() async {
        let tokenizer = StubCardTokenizer()
        tokenizer.stubbed = .failure(PaymentError.tokenizationFailed(message: "bad"))
        let useCase = DefaultAddSavedCardUseCase(
            tokenizer: tokenizer,
            repository: StubSavedCardRepository(),
            presenter: StubThreeDSPresenter(),
            pollVerification: StubPollVerification()
        )
        do {
            _ = try await useCase.execute()
            XCTFail("expected error")
        } catch let error as PaymentError {
            if case .tokenizationFailed = error { return }
            XCTFail("wrong error \(error)")
        } catch { XCTFail("wrong error type \(error)") }
    }
}

// MARK: - MakeDepositUseCase

final class MakeDepositUseCaseTests: XCTestCase {
    private func amount() -> Amount { Amount(minorUnits: 5000, currency: "AED") }

    func test_execute_passesNewCardSourceToRepository() async throws {
        let provider = StubSourceProvider()
        provider.stubbed = .newCardToken(CardToken(raw: "tok_NEW"), save: true)
        let repository = StubDepositRepository()
        let useCase = DefaultMakeDepositUseCase(
            sourceProvider: provider,
            repository: repository,
            presenter: StubThreeDSPresenter(),
            idempotency: StubIdempotency()
        )
        _ = try await useCase.execute(amount: amount(), selection: .newCard(saveForLater: true))
        XCTAssertEqual(provider.lastSelection, .newCard(saveForLater: true))
        XCTAssertEqual(repository.lastIdempotencyKey?.raw, "fixed-key")
        if case .newCardToken(let token, let save) = repository.lastSource {
            XCTAssertEqual(token.raw, "tok_NEW")
            XCTAssertTrue(save)
            return
        }
        XCTFail("expected newCardToken source, got \(String(describing: repository.lastSource))")
    }

    func test_execute_passesApplePaySourceToRepository() async throws {
        let provider = StubSourceProvider()
        provider.stubbed = .applePay(ApplePayTokenData(json: "{\"foo\":1}"))
        let repository = StubDepositRepository()
        let useCase = DefaultMakeDepositUseCase(
            sourceProvider: provider,
            repository: repository,
            presenter: StubThreeDSPresenter(),
            idempotency: StubIdempotency()
        )
        _ = try await useCase.execute(amount: amount(), selection: .applePay)
        if case .applePay(let data) = repository.lastSource {
            XCTAssertEqual(data.json, "{\"foo\":1}")
            return
        }
        XCTFail("expected applePay source")
    }

    func test_execute_completesWithoutThreeDS_whenStateAlreadyCompleted() async throws {
        let provider = StubSourceProvider()
        let repository = StubDepositRepository()
        let depositId = UUID()
        repository.createResult = .psp(resourceId: depositId, redirectUrl: nil)
        repository.snapshotResult = DepositSnapshot(id: depositId, state: .completed)
        let presenter = StubThreeDSPresenter()
        let useCase = DefaultMakeDepositUseCase(
            sourceProvider: provider,
            repository: repository,
            presenter: presenter,
            idempotency: StubIdempotency(),
            pollInterval: .milliseconds(10),
            pollTimeout: .seconds(1)
        )

        let outcome = try await useCase.execute(amount: amount(), selection: .savedCard(id: UUID()))
        XCTAssertEqual(presenter.presentations.count, 0)
        if case .completed(let id) = outcome { XCTAssertEqual(id, depositId); return }
        XCTFail("expected completed outcome")
    }

    func test_execute_failsOnFailedDeposit() async {
        let repository = StubDepositRepository()
        repository.snapshotResult = DepositSnapshot(id: UUID(), state: .failed)
        let useCase = DefaultMakeDepositUseCase(
            sourceProvider: StubSourceProvider(),
            repository: repository,
            presenter: StubThreeDSPresenter(),
            idempotency: StubIdempotency(),
            pollInterval: .milliseconds(10),
            pollTimeout: .seconds(1)
        )
        do {
            _ = try await useCase.execute(amount: amount(), selection: .savedCard(id: UUID()))
            XCTFail("expected failure")
        } catch let error as PaymentError {
            XCTAssertEqual(error, .verificationFailed)
        } catch {
            XCTFail("wrong error type")
        }
    }
}

// MARK: - Idempotency smoke

final class IdempotencyKeyTests: XCTestCase {
    func test_idempotencyKey_isUnique() {
        let a = IdempotencyKey.newRandom()
        let b = IdempotencyKey.newRandom()
        XCTAssertNotEqual(a, b)
    }
}
