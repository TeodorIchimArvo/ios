//
//  ToastPresenter.swift
//  DesignSystem
//

import Foundation
import SwiftUI

/// App-wide observable that owns the currently visible toast. Inject as an
/// `EnvironmentObject` at the host level (e.g. `TabsHolderView`) and call
/// `show(_:)` from anywhere downstream. The presenter handles auto-dismiss
/// itself; callers don't need to manage their own timers.
@MainActor
public final class ToastPresenter: ObservableObject {
    /// Process-wide instance. Use this as a default value in view-model
    /// initializers so the app's composition root passes the same presenter
    /// the SwiftUI overlay observes (`.toastOverlay(presenter: .shared)`).
    /// Per project convention, never reference `.shared` inside a type's
    /// body — accept a `ToastPresenter` in the init signature and let the
    /// default expression resolve it.
    public static let shared = ToastPresenter()

    @Published public private(set) var current: Toast?

    private var dismissTask: Task<Void, Never>?

    public init() {}

    /// Show a toast, replacing any currently visible one. The previous
    /// auto-dismiss timer is cancelled so the new toast gets its full
    /// duration on screen.
    public func show(_ toast: Toast) {
        dismissTask?.cancel()
        current = toast
        let duration = toast.duration
        dismissTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(duration))
            guard !Task.isCancelled else { return }
            await MainActor.run {
                // Only clear if this is still the same toast — otherwise a
                // newer `show` already replaced it and started its own timer.
                guard self?.current?.id == toast.id else { return }
                self?.current = nil
            }
        }
    }

    /// Hide the active toast immediately, if any.
    public func dismiss() {
        dismissTask?.cancel()
        current = nil
    }
}
