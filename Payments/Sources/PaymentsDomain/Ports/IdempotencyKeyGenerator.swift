import Foundation

public protocol IdempotencyKeyGenerator: Sendable {
    func newKey() -> IdempotencyKey
}

public struct UUIDIdempotencyKeyGenerator: IdempotencyKeyGenerator {
    public init() {}

    public func newKey() -> IdempotencyKey {
        IdempotencyKey.newRandom()
    }
}
