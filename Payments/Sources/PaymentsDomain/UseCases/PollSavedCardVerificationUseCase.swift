import Foundation

public protocol PollSavedCardVerificationUseCase: Sendable {
    func execute(chargeId: String) async throws -> SavedCard
}

public struct DefaultPollSavedCardVerificationUseCase: PollSavedCardVerificationUseCase {
    private let repository: SavedCardRepository
    private let pollInterval: Duration
    private let timeout: Duration

    public init(
        repository: SavedCardRepository,
        pollInterval: Duration = .milliseconds(1500),
        timeout: Duration = .seconds(60)
    ) {
        self.repository = repository
        self.pollInterval = pollInterval
        self.timeout = timeout
    }

    public func execute(chargeId: String) async throws -> SavedCard {
        let clock = ContinuousClock()
        let deadline = clock.now.advanced(by: timeout)
        while clock.now < deadline {
            let card = try await repository.get(id: nil, chargeId: chargeId, cardId: nil)
            if let terminal = terminal(for: card) { return terminal }
            try await Task.sleep(for: pollInterval)
        }
        throw PaymentError.verificationTimedOut
    }

    private func terminal(for card: SavedCard) -> SavedCard? {
        switch card.state {
        case .active: return card
        case .failed, .deleted, .pending: return nil
        }
    }
}
