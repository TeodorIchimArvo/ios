import Foundation

/// Opaque tokenized-card identifier issued by the PSP (Tap returns `tok_*`).
/// Wraps the raw string so it cannot be confused with other identifiers.
public struct CardToken: Hashable, Sendable {
    public let raw: String

    public init(raw: String) {
        self.raw = raw
    }
}
