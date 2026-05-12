import Foundation
import PassKit
import PaymentsDomain

@MainActor
public final class PassKitApplePayGateway: NSObject, ApplePayTokenizationGateway {
    private let configuration: TapPaymentsConfiguration
    private var pending: CheckedContinuation<ApplePayTokenData, Error>?
    private var hasResolved = false
    /// PassKit completion handle captured in `didAuthorizePayment`. The sheet
    /// stays in its spinner state until this is invoked; we hold it until
    /// `reportOutcome(_:)` is called so the success/failure animation reflects
    /// the actual backend result rather than firing optimistically.
    private var pendingAuthorizationCompletion: ((PKPaymentAuthorizationResult) -> Void)?

    public init(configuration: TapPaymentsConfiguration) {
        self.configuration = configuration
        super.init()
    }

    nonisolated public var isAvailable: Bool {
        PKPaymentAuthorizationController.canMakePayments() &&
        PKPaymentAuthorizationController.canMakePayments(usingNetworks: configuration.applePaySupportedNetworks)
    }

    public func authorize(amount: DomainMoneyValue) async throws -> ApplePayTokenData {
        guard isAvailable else { throw PaymentError.applePayUnavailable }
        let request = buildRequest(amount: amount)
        return try await withCheckedThrowingContinuation { continuation in
            self.pending = continuation
            self.hasResolved = false
            present(request: request)
        }
    }

    public func reportOutcome(_ outcome: PaymentProcessingOutcome) async {
        guard let completion = pendingAuthorizationCompletion else { return }
        pendingAuthorizationCompletion = nil
        let status: PKPaymentAuthorizationStatus = (outcome == .success) ? .success : .failure
        completion(PKPaymentAuthorizationResult(status: status, errors: nil))
    }

    private func buildRequest(amount: DomainMoneyValue) -> PKPaymentRequest {
        let request = PKPaymentRequest()
        request.merchantIdentifier = configuration.applePayMerchantId
        request.supportedNetworks = configuration.applePaySupportedNetworks
        request.merchantCapabilities = [.threeDSecure, .credit, .debit]
        request.countryCode = configuration.applePayCountryCode
        request.currencyCode = configuration.applePayCurrencyCode
        request.paymentSummaryItems = [
            PKPaymentSummaryItem(label: "Arvo", amount: NSDecimalNumber(value: Double(amount.minorAmount) / 100.0))
        ]
        return request
    }

    private func present(request: PKPaymentRequest) {
        let controller = PKPaymentAuthorizationController(paymentRequest: request)
        controller.delegate = self
        controller.present { [weak self] presented in
            guard !presented else { return }
            self?.resolve(.failure(PaymentError.applePayUnavailable))
        }
    }

    private func resolve(_ result: Result<ApplePayTokenData, Error>) {
        guard !hasResolved else { return }
        hasResolved = true
        let cont = pending
        pending = nil
        switch result {
        case .success(let data): cont?.resume(returning: data)
        case .failure(let error): cont?.resume(throwing: error)
        }
    }
}

extension PassKitApplePayGateway: PKPaymentAuthorizationControllerDelegate {
    nonisolated public func paymentAuthorizationController(
        _ controller: PKPaymentAuthorizationController,
        didAuthorizePayment payment: PKPayment,
        handler completion: @escaping (PKPaymentAuthorizationResult) -> Void
    ) {
        guard let json = String(data: payment.token.paymentData, encoding: .utf8) else {
            completion(PKPaymentAuthorizationResult(status: .failure, errors: nil))
            Task { @MainActor [weak self] in
                self?.resolve(.failure(PaymentError.unsupported(message: "Apple Pay token paymentData is not UTF-8")))
            }
            return
        }
        Task { @MainActor [weak self] in
            guard let self else {
                completion(PKPaymentAuthorizationResult(status: .failure, errors: nil))
                return
            }
            self.pendingAuthorizationCompletion = completion
            self.resolve(.success(ApplePayTokenData(json: json)))
        }
    }

    nonisolated public func paymentAuthorizationControllerDidFinish(_ controller: PKPaymentAuthorizationController) {
        controller.dismiss { [weak self] in
            Task { @MainActor [weak self] in
                self?.pendingAuthorizationCompletion = nil
                self?.resolve(.failure(PaymentError.applePayCancelled))
            }
        }
    }
}
