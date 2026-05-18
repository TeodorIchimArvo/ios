import Foundation

/// Result of a deposit submission as far as the domain layer is concerned.
/// The presentation layer reads this to decide what to render next.
public enum DepositOutcome: Hashable, Sendable {
    case completed(depositId: UUID)
    case wireInstructionsIssued(WireInstructions)
    case threeDSRequired(ThreeDSChallenge)
}
