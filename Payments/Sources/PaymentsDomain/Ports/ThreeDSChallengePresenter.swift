import Foundation

public protocol ThreeDSChallengePresenter: Sendable {
    /// Presents the 3DS challenge and returns when the user has either
    /// completed it (callback URL fired) or cancelled. The body of the
    /// callback URL is intentionally not exposed — the source of truth is the
    /// backend resource state, polled separately.
    func present(challenge: ThreeDSChallenge) async throws
}
