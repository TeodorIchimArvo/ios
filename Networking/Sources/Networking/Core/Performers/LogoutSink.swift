//
//  LogoutSink.swift
//  Networking
//
//  Abstracts "tell the app to log the user out". Production wires this to
//  `NotificationCenter` so app code can observe `Notification.Name.userShouldLogOut`
//  and clear the Supabase session + route to login. Tests inject a recording impl.
//

import Foundation

public protocol LogoutSink {
    /// Signal that the current user must be logged out. Implementations must
    /// not throw; failures are silently swallowed (this is a best-effort
    /// side effect on top of the original network error the caller already sees).
    func notify() async
}

public extension Notification.Name {
    /// Posted by `NotificationLogoutSink` when the auth performer detects
    /// a `.unauthorized` response. Observe in `AppRootView` (or a session
    /// manager) to clear the Supabase session and route to login.
    static let userShouldLogOut = Notification.Name("co.arvo.networking.userShouldLogOut")
}

public struct NotificationLogoutSink: LogoutSink {
    private let notificationCenter: NotificationCenter

    public init(notificationCenter: NotificationCenter = .default) {
        self.notificationCenter = notificationCenter
    }

    public func notify() async {
        await MainActor.run {
            notificationCenter.post(name: .userShouldLogOut, object: nil)
        }
    }
}
