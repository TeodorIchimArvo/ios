//
//  SumsubLauncher.swift
//  Arvo
//
//  Thin wrapper around the Sumsub Mobile SDK. The client never speaks to
//  Sumsub REST or holds Sumsub secrets — only the short-lived access token
//  issued by the Arvo backend (via `POST /api/v1/kyc/status`) is handed to
//  the SDK. When the SDK signals token expiration, we call back to the Arvo
//  backend for a fresh token. When the SDK finishes — successfully or
//  otherwise — the caller should re-call `POST /api/v1/kyc/status` to refresh
//  the persisted state, since the SDK callback is *not* the source of truth.
//
//  Mirrors Android's `SumsubVerificationLauncher` (commit fa98930).
//

import Foundation
import UIKit
import IdensicMobileSDK

@MainActor
enum SumsubLauncher {
    /// Strong reference to the live SDK instance for the duration of a
    /// verification session. Released in `onDidDismiss`. We hold it
    /// ourselves rather than relying on the presented view-controller
    /// chain so a future SDK revision that defers presentation can't
    /// drop the instance underneath us.
    private static var current: SNSMobileSDK?

    /// Launch the Sumsub Mobile SDK presented modally on top of the current
    /// view hierarchy.
    ///
    /// - Parameters:
    ///   - accessToken: short-lived access token returned by
    ///     `POST /api/v1/kyc/status` → `sdk.accessToken`.
    ///   - refreshAccessToken: async closure invoked by the SDK when the
    ///     current token expires mid-flow. Should re-call
    ///     `POST /api/v1/kyc/status` and return the fresh
    ///     `sdk.accessToken`. Returning `nil` aborts the SDK session.
    ///   - onDidDismiss: invoked once the SDK has been dismissed (user
    ///     cancelled, finished, or aborted). The caller is expected to
    ///     re-poll `POST /api/v1/kyc/status` to learn the authoritative
    ///     applicant state — the SDK callback alone is not authoritative.
    static func launch(
        accessToken: String,
        refreshAccessToken: @escaping () async -> String?,
        onDidDismiss: @escaping () -> Void
    ) {
        guard current == nil else {
            print("ℹ️ SumsubLauncher.launch ignored — SDK already presenting")
            return
        }
        guard let topViewController = topViewController() else {
            print("❌ SumsubLauncher: could not find top view controller")
            onDidDismiss()
            return
        }

        let sdk = SNSMobileSDK(accessToken: accessToken)
        current = sdk

        // Token-expiration callback. The SDK calls this on a worker thread
        // and waits synchronously on the `onComplete` invocation; bridge to
        // the supplied async refresh and forward whatever it returns. nil
        // tells the SDK to abort.
        sdk.tokenExpirationHandler { onComplete in
            Task {
                let refreshed = await refreshAccessToken()
                onComplete(refreshed)
            }
        }

        // We deliberately discard the SDK's `info` payload — the backend's
        // `POST /api/v1/kyc/status` is the only authoritative source of the
        // applicant state, and the caller re-polls it on dismissal.
        sdk.onDidDismiss { _ in
            Task { @MainActor in
                Self.current = nil
                onDidDismiss()
            }
        }

        sdk.present(from: topViewController)
    }

    private static func topViewController() -> UIViewController? {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let root = (scene.windows.first(where: \.isKeyWindow) ?? scene.windows.first)?.rootViewController else {
            return nil
        }
        var top = root
        while let presented = top.presentedViewController { top = presented }
        return top
    }
}
