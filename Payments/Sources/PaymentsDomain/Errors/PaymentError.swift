import Foundation

/// User-facing failures for any payment-method action.
public enum PaymentError: Error, Hashable, Sendable {
    case tokenizationFailed(message: String)
    case cardEntryCancelled
    case applePayUnavailable
    case applePayCancelled
    case threeDSCancelled
    case verificationTimedOut
    case verificationFailed
    case network(message: String)
    case unsupported(message: String)
    case unknown(message: String)
}
