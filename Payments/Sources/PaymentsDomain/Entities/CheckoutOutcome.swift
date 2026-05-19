import Foundation

/// Terminal result of a checkout submission. `.threeDSRequired` is reserved
/// for callers that drive 3DS themselves; the default use case resolves the
/// challenge inline and always returns `.completed` or `.wireInstructionsIssued`.
public enum CheckoutOutcome: Hashable, Sendable {
    case completed(orderId: UUID)
    case wireInstructionsIssued(WireInstructions, orderId: UUID)
    case threeDSRequired(ThreeDSChallenge)
}
