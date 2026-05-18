//
//  SumsubLauncher.swift
//  Arvo
//

import Foundation
import UIKit
import IdensicMobileSDK

@MainActor
enum SumsubLauncher {
    enum DismissOutcome: String {
        case didNotSubmit
        case awaitingDecision
        case rejected
        case approved
    }

    private static var current: SNSMobileSDK?

    static func launch(
        accessToken: String,
        refreshAccessToken: @escaping () async -> String?,
        onDidDismiss: @escaping (DismissOutcome) -> Void
    ) {
        guard current == nil else {
            print("ℹ️ SumsubLauncher.launch ignored — SDK already presenting")
            return
        }
        guard let topViewController = topViewController() else {
            print("❌ SumsubLauncher: could not find top view controller")
            onDidDismiss(.didNotSubmit)
            return
        }

        let sdk = SNSMobileSDK(accessToken: accessToken)
        current = sdk

        sdk.tokenExpirationHandler { onComplete in
            Task {
                let refreshed = await refreshAccessToken()
                onComplete(refreshed)
            }
        }

        sdk.onDidDismiss { sdk in
            let outcome = Self.outcome(for: sdk.status)
            Task { @MainActor in
                Self.current = nil
                onDidDismiss(outcome)
            }
        }

        sdk.present(from: topViewController)
    }

    private static func outcome(for status: SNSMobileSDK.Status) -> DismissOutcome {
        switch status {
        case .ready, .failed, .initial, .incomplete:
            return .didNotSubmit
        case .pending, .temporarilyDeclined:
            return .awaitingDecision
        case .finallyRejected:
            return .rejected
        case .approved:
            return .approved
        @unknown default:
            return .didNotSubmit
        }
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
