import CommonDomain
import Foundation

public protocol MakeDepositUseCase: Sendable {
    func execute(amount: Amount, selection: PaymentMethodSelection) async throws -> DepositOutcome
}

public struct DefaultMakeDepositUseCase: MakeDepositUseCase {
    private let sourceProvider: PaymentSourceProvider
    private let repository: DepositRepository
    private let presenter: ThreeDSChallengePresenter
    private let idempotency: IdempotencyKeyGenerator
    private let pollInterval: Duration
    private let pollTimeout: Duration

    public init(
        sourceProvider: PaymentSourceProvider,
        repository: DepositRepository,
        presenter: ThreeDSChallengePresenter,
        idempotency: IdempotencyKeyGenerator,
        pollInterval: Duration = .milliseconds(1500),
        pollTimeout: Duration = .seconds(60)
    ) {
        self.sourceProvider = sourceProvider
        self.repository = repository
        self.presenter = presenter
        self.idempotency = idempotency
        self.pollInterval = pollInterval
        self.pollTimeout = pollTimeout
    }

    public func execute(amount: Amount, selection: PaymentMethodSelection) async throws -> DepositOutcome {
        let source = try await sourceProvider.obtain(selection: selection, amount: amount)
        let result: DepositCreationResult
        do {
            result = try await repository.create(idempotencyKey: idempotency.newKey(), amount: amount, source: source)
        } catch {
            await sourceProvider.reportProcessingOutcome(.failure, for: selection)
            throw error
        }
        await sourceProvider.reportProcessingOutcome(.success, for: selection)
        return try await resolve(result: result)
    }

    private func resolve(result: DepositCreationResult) async throws -> DepositOutcome {
        switch result {
        case .wireInstructions(let instructions):
            return .wireInstructionsIssued(instructions)
        case .psp(let resourceId, let redirectUrl):
            return try await resolvePsp(resourceId: resourceId, redirectUrl: redirectUrl)
        }
    }

    private func resolvePsp(resourceId: UUID, redirectUrl: URL?) async throws -> DepositOutcome {
        guard let redirect = redirectUrl else {
            return try await pollUntilTerminal(resourceId: resourceId)
        }
        let challenge = ThreeDSChallenge(redirectUrl: redirect, kind: .deposit(depositId: resourceId))
        try await presenter.present(challenge: challenge)
        return try await pollUntilTerminal(resourceId: resourceId)
    }

    private func pollUntilTerminal(resourceId: UUID) async throws -> DepositOutcome {
        let deadline = ContinuousClock().now.advanced(by: pollTimeout)
        while ContinuousClock().now < deadline {
            let snapshot = try await repository.snapshot(id: resourceId, chargeId: nil)
            switch snapshot.state {
            case .completed, .captured:
                return .completed(depositId: snapshot.id)
            case .failed:
                throw PaymentError.verificationFailed
            case .created, .initiated:
                try await Task.sleep(for: pollInterval)
            }
        }
        throw PaymentError.verificationTimedOut
    }
}
