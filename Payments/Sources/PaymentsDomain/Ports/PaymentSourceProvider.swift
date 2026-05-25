import CommonDomain
import Foundation

/// Bridges a user's `PaymentMethodSelection` to a concrete `PaymentSource` by
/// invoking the appropriate SDK gateway. The single point of reuse across
/// every payment context (deposit, checkout, …).
public protocol PaymentSourceProvider: Sendable {
    func obtain(
        selection: PaymentMethodSelection,
        amount: Amount
    ) async throws -> PaymentSource

    /// Notifies any SDK that requires a deferred outcome (Apple Pay's still-
    /// open sheet) about how the backend handled the token returned from
    /// `obtain`. Implementations route only when the selection requires it;
    /// for card / saved-card flows this is a no-op.
    func reportProcessingOutcome(
        _ outcome: PaymentProcessingOutcome,
        for selection: PaymentMethodSelection
    ) async
}
