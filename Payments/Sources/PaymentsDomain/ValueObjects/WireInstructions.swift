import CommonDomain
import Foundation

/// Wire-transfer instructions the backend returns when the user creates a
/// wire deposit. The encrypted virtual account number from the API is
/// intentionally not surfaced — the UI only ever shows the human-readable
/// IBAN.
public struct WireInstructions: Hashable, Sendable {
    public let bankName: String
    /// Optional — the backend may omit it for some banks.
    public let swiftBic: String?
    public let beneficiaryName: String
    public let iban: String
    public let reference: String?
    public let amount: Amount

    public init(
        bankName: String,
        swiftBic: String?,
        beneficiaryName: String,
        iban: String,
        reference: String?,
        amount: Amount
    ) {
        self.bankName = bankName
        self.swiftBic = swiftBic
        self.beneficiaryName = beneficiaryName
        self.iban = iban
        self.reference = reference
        self.amount = amount
    }
}
