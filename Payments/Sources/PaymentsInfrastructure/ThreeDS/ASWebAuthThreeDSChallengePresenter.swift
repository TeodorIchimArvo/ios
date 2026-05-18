import Foundation
import AuthenticationServices
import PaymentsDomain

/// Presents the 3DS redirect URL via `ASWebAuthenticationSession`. Dismisses
/// itself when the configured callback URL scheme is hit. The body of the
/// callback is intentionally ignored — the source of truth is the backend
/// resource state, polled separately by the use case.
@MainActor
public final class ASWebAuthThreeDSChallengePresenter: NSObject, ThreeDSChallengePresenter {
    private let callbackURLScheme: String
    private weak var anchor: ASPresentationAnchor?

    public init(callbackURLScheme: String, anchor: ASPresentationAnchor? = nil) {
        self.callbackURLScheme = callbackURLScheme
        self.anchor = anchor
    }

    nonisolated public func present(challenge: ThreeDSChallenge) async throws {
        try await runSession(url: challenge.redirectUrl)
    }

    @MainActor
    private func runSession(url: URL) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            let session = ASWebAuthenticationSession(url: url, callbackURLScheme: callbackURLScheme) { _, error in
                if let error = error as? ASWebAuthenticationSessionError, error.code == .canceledLogin {
                    // TODO: Remove this hack. Backend currently returns a
                    // `localhost` 3DS redirect URL that `ASWebAuthenticationSession`
                    // can't open, so cancellation is treated as success while
                    // verification is driven manually from Insomnia. Once the
                    // backend issues a real reachable redirect URL, restore the
                    // original behaviour:
                    //   continuation.resume(throwing: PaymentError.threeDSCancelled)
                    continuation.resume()
                    return
                }
                if let error {
                    continuation.resume(throwing: PaymentError.network(message: error.localizedDescription))
                    return
                }
                continuation.resume()
            }
            session.presentationContextProvider = self
            session.prefersEphemeralWebBrowserSession = false
            session.start()
        }
    }
}

extension ASWebAuthThreeDSChallengePresenter: ASWebAuthenticationPresentationContextProviding {
    nonisolated public func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        MainActor.assumeIsolated { resolveAnchor() }
    }

    @MainActor
    private func resolveAnchor() -> ASPresentationAnchor {
        if let anchor { return anchor }
        let scenes = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
        return scenes.first { $0.isKeyWindow } ?? ASPresentationAnchor()
    }
}
