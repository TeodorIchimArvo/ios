import Foundation
import PassKit
import PaymentsInfrastructure

/// Reads Tap Payments configuration from `Info.plist`. No env-var fallback, no
/// hardcoded constants — a missing key crashes loud at first use so a
/// misconfigured build is caught before any payment UI renders.
enum TapPaymentsConfig {
    private enum Key {
        static let publicKey = "TapPublicKey"
        static let tapMerchantId = "TapMerchantId"
        static let applePayMerchantId = "TapApplePayMerchantId"
        static let callbackScheme = "TapThreeDSCallbackScheme"
    }

    /// Networks supported for Apple Pay. Arvo only accepts Visa and
    /// Mastercard — matches the `acceptance.supportedSchemes` filter applied
    /// to the card form via `TapCardConfigBuilder`.
    private static let supportedNetworks: [PKPaymentNetwork] = [.visa, .masterCard]

    static func resolve() -> TapPaymentsConfiguration {
        TapPaymentsConfiguration(
            publicKey: requireString(Key.publicKey),
            tapMerchantId: optionalString(Key.tapMerchantId),
            applePayMerchantId: requireString(Key.applePayMerchantId),
            applePaySupportedNetworks: supportedNetworks,
            threeDSCallbackURLScheme: requireString(Key.callbackScheme)
        )
    }

    private static func requireString(_ key: String) -> String {
        guard let value = Bundle.main.object(forInfoDictionaryKey: key) as? String, !value.isEmpty else {
            fatalError("Missing required Info.plist entry: \(key)")
        }
        return value
    }

    /// Returns nil for missing keys or empty strings — used for opt-in fields
    /// that the SDK derives from the public key when omitted.
    private static func optionalString(_ key: String) -> String? {
        let value = Bundle.main.object(forInfoDictionaryKey: key) as? String
        guard let value, !value.isEmpty else {
            return nil
        }
        return value
    }
}
