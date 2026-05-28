//
//  View+ToastOverlay.swift
//  DesignSystem
//

import SwiftUI

public extension View {
    /// Installs the bottom-anchored toast overlay driven by `presenter`.
    /// Call this once at the highest level that should remain visible while
    /// the toast is on screen (typically the tab host). Sheets and modals
    /// presented above this view will cover the toast — this is by design;
    /// the parent that owns the sheet should dismiss it before triggering
    /// the toast.
    func toastOverlay(presenter: ToastPresenter) -> some View {
        modifier(ToastOverlayModifier(presenter: presenter))
    }
}

private struct ToastOverlayModifier: ViewModifier {
    @ObservedObject var presenter: ToastPresenter

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let toast = presenter.current {
                    ToastView(toast: toast, onDismiss: presenter.dismiss)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .id(toast.id)
                }
            }
            .animation(.easeInOut(duration: 0.3), value: presenter.current)
    }
}
