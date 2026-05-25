import CommonDomain
import Foundation

public protocol ApplePayTokenizationGateway: Sendable {
    /// Whether Apple Pay is available on this device for the configured
    /// merchant + supported networks. Used to gate the UI row.
    var isAvailable: Bool { get }

    /// Presents the Apple Pay sheet and resumes with the raw token data once
    /// the user authorizes. The sheet stays open in a processing state until
    /// the caller invokes `reportOutcome(_:)`. Throws `.applePayCancelled`
    /// if the user dismisses before authorizing.
    func authorize(amount: Amount) async throws -> ApplePayTokenData

    /// Tells the still-open Apple Pay sheet whether backend processing of
    /// the token returned by `authorize` succeeded so it can dismiss with
    /// the right visual feedback (green check vs red X). No-op if the sheet
    /// has already dismissed (e.g. PassKit's ~30s completion timeout
    /// elapsed). MUST be called promptly after `authorize` resumes.
    func reportOutcome(_ outcome: PaymentProcessingOutcome) async
}
