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
    /// `ASWebAuthenticationSession` must be retained for its whole lifetime —
    /// Apple deallocates it otherwise, which tears the browser down and the
    /// completion fires with a context/cancel error. Held here and cleared
    /// only when the session completes.
    private var session: ASWebAuthenticationSession?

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
            let session = ASWebAuthenticationSession(url: url, callbackURLScheme: callbackURLScheme) { [weak self] _, error in
                // The session is terminal here — release the strong hold so it
                // can deallocate.
                self?.session = nil
                if let error = error as? ASWebAuthenticationSessionError, error.code == .canceledLogin {
                    #if DEBUG
                    // DEBUG-ONLY hack. Backend currently returns a `localhost`
                    // 3DS redirect URL that `ASWebAuthenticationSession` can't
                    // open, so in dev a cancel is treated as success while
                    // verification is driven manually from Insomnia. Gated to
                    // DEBUG so it can never reach a Prod TestFlight/App Store
                    // build. Delete this branch entirely once the backend
                    // issues a real reachable redirect URL.
                    continuation.resume()
                    #else
                    continuation.resume(throwing: PaymentError.threeDSCancelled)
                    #endif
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
            // Retain for the session's whole lifetime — Apple deallocates it
            // otherwise, tearing down the browser mid-flow.
            self.session = session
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
        let windowScenes = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
        // Prefer the foreground-active scene; the checkout sheet is presented
        // inside a UIKit-hosted resizable sheet, so the app's main window may
        // not be flagged `isKeyWindow` at the moment 3DS starts.
        let scene = windowScenes.first { $0.activationState == .foregroundActive }
            ?? windowScenes.first
        let windows = scene?.windows ?? []
        if let key = windows.first(where: { $0.isKeyWindow }) { return key }
        if let visible = windows.first(where: { !$0.isHidden }) { return visible }
        if let anyWindow = windows.first { return anyWindow }
        // Last resort: a window bound to a real scene. Never return a detached
        // `ASPresentationAnchor()` — that triggers ASWebAuthenticationSession
        // error 3 (presentationContextInvalid).
        if let scene { return UIWindow(windowScene: scene) }
        return ASPresentationAnchor()
    }
}
