import CommonDomain
import Foundation
import PaymentsDomain

public struct DefaultMakeCheckoutUseCase: MakeCheckoutUseCase {
    private let sourceProvider: CheckoutSourceProvider
    private let repository: CheckoutRepository
    private let presenter: ThreeDSChallengePresenter
    private let pollInterval: Duration
    private let pollTimeout: Duration

    public init(
        sourceProvider: CheckoutSourceProvider,
        repository: CheckoutRepository,
        presenter: ThreeDSChallengePresenter,
        pollInterval: Duration = .milliseconds(1500),
        pollTimeout: Duration = .seconds(60)
    ) {
        self.sourceProvider = sourceProvider
        self.repository = repository
        self.presenter = presenter
        self.pollInterval = pollInterval
        self.pollTimeout = pollTimeout
    }

    public func execute(
        orderId: UUID,
        amount: Amount,
        selection: CheckoutMethodSelection,
        applyRewards: Bool
    ) async throws -> CheckoutOutcome {
        let source = try await sourceProvider.obtain(selection: selection, amount: amount)
        let result: CheckoutCreationResult
        do {
            result = try await repository.checkout(orderId: orderId, source: source, applyRewards: applyRewards)
        } catch {
            await sourceProvider.reportProcessingOutcome(.failure, for: selection)
            throw error
        }
        // Only report success once the flow is genuinely terminal-success.
        // `resolve()` may still run 3DS / polling, either of which can fail
        // or be cancelled — those must surface as `.failure`, not `.success`.
        do {
            let outcome = try await resolve(result: result)
            await sourceProvider.reportProcessingOutcome(.success, for: selection)
            return outcome
        } catch {
            await sourceProvider.reportProcessingOutcome(.failure, for: selection)
            throw error
        }
    }

    private func resolve(result: CheckoutCreationResult) async throws -> CheckoutOutcome {
        switch result {
        case .completed(let id):
            return .completed(orderId: id)
        case .wireInstructions(let instructions, let id):
            return .wireInstructionsIssued(instructions, orderId: id)
        case .psp(let id, let redirectUrl):
            return try await resolvePsp(orderId: id, redirectUrl: redirectUrl)
        }
    }

    private func resolvePsp(orderId: UUID, redirectUrl: URL?) async throws -> CheckoutOutcome {
        if let redirect = redirectUrl {
            let challenge = ThreeDSChallenge(redirectUrl: redirect, kind: .checkout(orderId: orderId))
            try await presenter.present(challenge: challenge)
        }
        return try await pollUntilTerminal(orderId: orderId)
    }

    private func pollUntilTerminal(orderId: UUID) async throws -> CheckoutOutcome {
        let deadline = ContinuousClock().now.advanced(by: pollTimeout)
        while ContinuousClock().now < deadline {
            let snapshot = try await repository.snapshot(orderId: orderId)
            switch snapshot.state {
            case .completed:
                return .completed(orderId: snapshot.id)
            case .cancelled:
                throw PaymentError.verificationFailed
            case .pending:
                try await Task.sleep(for: pollInterval)
            }
        }
        throw PaymentError.verificationTimedOut
    }
}
