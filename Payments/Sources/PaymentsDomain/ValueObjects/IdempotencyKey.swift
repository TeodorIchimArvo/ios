import Foundation

/// Idempotency token sent on every payment-initiating request so retries
/// don't double-charge.
public struct IdempotencyKey: Hashable, Sendable {
    public let raw: String

    public init(raw: String) {
        self.raw = raw
    }

    public static func newRandom() -> IdempotencyKey {
        IdempotencyKey(raw: UUID().uuidString)
    }
}
