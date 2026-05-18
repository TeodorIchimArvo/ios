import Foundation

/// Drives the PSP-hosted card form to a tokenized result. Implementations
/// own the SDK lifecycle and bridge its delegate callbacks to async/await.
public protocol CardTokenizationGateway: Sendable {
    /// Suspends until the user has produced a valid card token, the user
    /// cancels, or the SDK reports an error. Implementations are expected to
    /// surface a fully-rendered form (the caller has already presented the
    /// SwiftUI host view).
    func tokenize() async throws -> TokenizedCard

    /// Flushes any in-flight `tokenize()` call with `PaymentError.cardEntryCancelled`.
    /// The host view calls this from `onDisappear` so a dismissed form doesn't
    /// leave the gateway wedged for the rest of the session. No-op if no
    /// tokenization is pending.
    func cancel()
}
