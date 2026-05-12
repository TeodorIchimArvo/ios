import Foundation

/// Raw `PKPaymentToken.paymentData` bytes serialized to a JSON string.
/// The backend exchanges this server-to-server with the PSP — iOS never holds
/// the secret API key.
public struct ApplePayTokenData: Hashable, Sendable {
    public let json: String

    public init(json: String) {
        self.json = json
    }
}
