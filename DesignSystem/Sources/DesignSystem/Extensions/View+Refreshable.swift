//
//  View+Refreshable.swift
//  DesignSystem
//

import SwiftUI

public extension View {
    /// Pull-to-refresh that survives the gesture-end cancellation SwiftUI
    /// applies to `.refreshable` on a `ScrollView` (iOS 16+).
    ///
    /// SwiftUI cancels the `.refreshable` action's task the moment the user
    /// lifts their finger, which propagates `CancellationError` into any
    /// in-flight `URLSession` request started inside the closure. Wrapping
    /// the work in an unstructured `Task { … }.value` detaches it from that
    /// cancellation chain so the refresh runs to completion.
    ///
    /// See: https://stackoverflow.com/q/74977787
    func nonCancellingRefreshable(action: @escaping @Sendable () async -> Void) -> some View {
        refreshable {
            await Task { await action() }.value
        }
    }
}
