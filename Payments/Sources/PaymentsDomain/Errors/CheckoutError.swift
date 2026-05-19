import Foundation

/// Checkout-flow failures. Wraps the shared `PaymentError` for the generic
/// payment-method failures and adds `orderExpired`, which only the
/// order-reservation flow can produce. Deposit / add-card flows surface
/// `PaymentError` directly and never see this type.
public enum CheckoutError: Error, Hashable, Sendable {
    case payment(PaymentError)
    case orderExpired
}
