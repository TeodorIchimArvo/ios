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
        guard let redirect = receipt.redirectUrl, let verifyId = receipt.verifyId else {
            return try await fetchActive(verifyId: receipt.verifyId)
        }
        let challenge = ThreeDSChallenge(redirectUrl: redirect, kind: .savedCardVerification(verifyId: verifyId))
        try await presenter.present(challenge: challenge)
        return try await pollVerification.execute(verifyId: verifyId)
    }

    private func fetchActive(verifyId: String?) async throws -> SavedCard {
        guard let verifyId else { throw PaymentError.unknown(message: "Missing verifyId") }
        return try await repository.get(id: nil, verifyId: verifyId, cardId: nil)
    }
}
