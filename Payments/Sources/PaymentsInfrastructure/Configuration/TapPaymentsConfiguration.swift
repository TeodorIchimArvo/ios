import Foundation
import PassKit

/// Runtime configuration consumed by the Tap Card SDK and the PassKit
/// gateway. Keys are read once at app launch and held immutable.
public struct TapPaymentsConfiguration: Sendable {
    public let publicKey: String
    public let tapMerchantId: String?
    public let applePayMerchantId: String
    public let applePaySupportedNetworks: [PKPaymentNetwork]
    public let applePayCountryCode: String
    public let applePayCurrencyCode: String
    public let threeDSCallbackURLScheme: String

    public init(
        publicKey: String,
        tapMerchantId: String?,
        applePayMerchantId: String,
        applePaySupportedNetworks: [PKPaymentNetwork],
        applePayCountryCode: String = "AE",
        applePayCurrencyCode: String = "AED",
        threeDSCallbackURLScheme: String
    ) {
        self.publicKey = publicKey
        self.tapMerchantId = tapMerchantId
        self.applePayMerchantId = applePayMerchantId
        self.applePaySupportedNetworks = applePaySupportedNetworks
        self.applePayCountryCode = applePayCountryCode
        self.applePayCurrencyCode = applePayCurrencyCode
        self.threeDSCallbackURLScheme = threeDSCallbackURLScheme
    }
}
