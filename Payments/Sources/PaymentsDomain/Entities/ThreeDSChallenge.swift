import Foundation

/// A pending 3DS step. The redirect URL is the page the SDK / browser must
/// navigate to. The poll target tells callers which backend resource is the
/// authoritative state once the user returns.
public struct ThreeDSChallenge: Hashable, Sendable {
    public enum Kind: Hashable, Sendable {
        case savedCardVerification(chargeId: String)
        case deposit(depositId: UUID)
        case checkout(orderId: UUID)
    }

    public let redirectUrl: URL
    public let kind: Kind

    public init(redirectUrl: URL, kind: Kind) {
        self.redirectUrl = redirectUrl
        self.kind = kind
    }
}
