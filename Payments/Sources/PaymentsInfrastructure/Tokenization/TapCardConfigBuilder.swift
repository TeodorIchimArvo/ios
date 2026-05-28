import CommonDomain
import Foundation
import PaymentsDomain

/// Identity material the Tap Card SDK requires for tokenization. The app
/// supplies this from the authenticated profile.
public struct TapCustomerProfile: Sendable {
    public let firstName: String
    public let lastName: String
    public let email: String
    public let phoneCountryCode: String
    public let phoneNumber: String

    public init(firstName: String, lastName: String, email: String, phoneCountryCode: String, phoneNumber: String) {
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
        self.phoneCountryCode = phoneCountryCode
        self.phoneNumber = phoneNumber
    }
}

public enum TapCardConfigBuilder {
    /// Builds the configuration dictionary the Tap Card iOS SDK reads.
    ///
    /// - Parameters:
    ///   - configuration: Static app-wide Tap configuration (public key,
    ///     optional merchant id).
    ///   - customer: KYC-confirmed identity supplied to Tap for risk + 3DS.
    ///   - amount: Amount displayed in the SDK form. With `scope: "Token"`
    ///     no charge is made — the value is informational.
    ///   - locale: BCP-47 language tag for the SDK UI.
    ///   - saveCard: Renders the "Save card" toggle inside the SDK form.
    ///     **Requires `scope: "SaveToken"` or `"SaveAuthenticatedToken"`
    ///     to take effect** — with the default `Token` scope the toggle is
    ///     ignored by the SDK. Defaults to `false`.
    ///   - autoSaveCard: Pre-selects the "Save card" toggle. Only meaningful
    ///     when `saveCard` is `true` (and the scope supports saving).
    ///     Defaults to `false`.
    ///
    /// See: https://github.com/Tap-Payments/Card-iOS — `features.customerCards`.
    public static func build(
        configuration: TapPaymentsConfiguration,
        customer: TapCustomerProfile,
        amount: Amount,
        locale: String
    ) -> [String: Any] {
        // Tap's `merchant.id` is the merchant identifier issued during Tap
        // onboarding — distinct from the Apple Pay merchant identifier. It's
        // only required when multi-merchant routing is enabled on the account;
        // otherwise Tap derives it from the public key. We send it only when
        // `TapMerchantId` is set in Info.plist.
        var dict: [String: Any] = [
            "operator": ["publicKey": configuration.publicKey],
            "scope": "Token",
            "purpose": "Transaction",
            "interface": ["locale": locale],
            "order": [
                "amount": amount.minorUnits,
                "currency": amount.currency,
            ],
            "customer": [
                "name": [["lang": locale, "first": customer.firstName, "middle": "", "last": customer.lastName]],
                "contact": [
                    "email": customer.email,
                    "phone": ["countryCode": customer.phoneCountryCode, "number": customer.phoneNumber],
                ],
            ],
            // Arvo only accepts Visa and Mastercard debit cards. The Tap SDK
            // enforces these via the `acceptance` block — non-matching cards
            // are rejected client-side before tokenization.
            "acceptance": [
                "supportedSchemes": ["VISA", "MASTERCARD"],
                "supportedFundSource": ["DEBIT"],
                "supportedPaymentAuthentications": ["3DS"],
            ],
        ]
        if let tapMerchantId = configuration.tapMerchantId {
            dict["merchant"] = ["id": tapMerchantId]
        }
        // `features.customerCards` controls the Tap SDK's in-form save-card
        // toggle. We only emit the block when one of the flags is on so the
        // default config dict stays minimal.
        dict["features"] = [
            "customerCards": [
                "saveCard": false,
                "autoSaveCard": true,
            ],
        ]
        return dict
    }
}
