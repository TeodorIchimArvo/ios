import Foundation

/// Result of submitting a tokenized payment to the backend. Used to drive
/// the Apple Pay sheet's success/failure animation: the sheet must stay
/// open in a "processing" state until the backend has accepted the token,
/// then dismiss with the right visual feedback. PassKit gives roughly
/// 30 seconds to report this before timing out the sheet.
public enum PaymentProcessingOutcome: Sendable, Hashable {
    case success
    case failure
}
