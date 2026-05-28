import Foundation

public protocol AddSavedCardUseCase: Sendable {
    func execute() async throws -> SavedCard
}

public struct DefaultAddSavedCardUseCase: AddSavedCardUseCase {
    private let tokenizer: CardTokenizationGateway
    private let repository: SavedCardRepository
    private let presenter: ThreeDSChallengePresenter
    private let pollVerification: PollSavedCardVerificationUseCase

    public init(
        tokenizer: CardTokenizationGateway,
        repository: SavedCardRepository,
        presenter: ThreeDSChallengePresenter,
        pollVerification: PollSavedCardVerificationUseCase
    ) {
        self.tokenizer = tokenizer
        self.repository = repository
        self.presenter = presenter
        self.pollVerification = pollVerification
    }

    public func execute() async throws -> SavedCard {
        let token = try await tokenizer.tokenize().token
        let receipt = try await repository.create(tokenId: token)
        guard let redirect = receipt.redirectUrl, let chargeId = receipt.chargeId else {
            return try await fetchActive(chargeId: receipt.chargeId)
        }
        let challenge = ThreeDSChallenge(redirectUrl: redirect, kind: .savedCardVerification(chargeId: chargeId))
        try await presenter.present(challenge: challenge)
        return try await pollVerification.execute(chargeId: chargeId)
    }

    private func fetchActive(chargeId: String?) async throws -> SavedCard {
        guard let chargeId else { throw PaymentError.unknown(message: "Missing chargeId") }
        return try await repository.get(id: nil, chargeId: chargeId, cardId: nil)
    }
}
