import Foundation
import PaymentsDomain

/// Async/await bridge over a `TapCardSwiftUICoordinator`. The view layer
/// owns the coordinator instance and embeds the SDK form; this gateway
/// merely waits for either an `onSuccess` or `onError` to fire after the
/// caller invokes `generateToken()`.
///
/// Usage: the host view calls `coordinator.generateToken()` when the user
/// taps "Continue"; this gateway's `tokenize()` resumes when the SDK
/// reports a result.
public final class TapCardTokenizationGateway: CardTokenizationGateway, @unchecked Sendable {
    private let coordinator: TapCardSwiftUICoordinator
    private let lock = NSLock()
    private var pending: CheckedContinuation<CardToken, Error>?

    public init(coordinator: TapCardSwiftUICoordinator) {
        self.coordinator = coordinator
        self.coordinator.onSuccess = { [weak self] json in self?.resolveSuccess(json: json) }
        self.coordinator.onError = { [weak self] message in self?.resolveError(message: message) }
    }

    public func tokenize() async throws -> CardToken {
        try await withCheckedThrowingContinuation { continuation in
            install(continuation: continuation)
        }
    }

    public func cancel() {
        deliver(result: .failure(PaymentError.cardEntryCancelled))
    }

    private func install(continuation: CheckedContinuation<CardToken, Error>) {
        lock.lock()
        defer { lock.unlock() }
        if pending != nil {
            continuation.resume(throwing: PaymentError.unsupported(message: "Tokenization already in flight"))
            return
        }
        pending = continuation
    }

    private func resolveSuccess(json: String) {
        let result = Result { try TapTokenResponseDecoder.decode(json).token }
        deliver(result: result)
    }

    private func resolveError(message: String) {
        deliver(result: .failure(PaymentError.tokenizationFailed(message: message)))
    }

    private func deliver(result: Result<CardToken, Error>) {
        lock.lock()
        let cont = pending
        pending = nil
        lock.unlock()
        guard let cont else { return }
        switch result {
        case .success(let token): cont.resume(returning: token)
        case .failure(let error): cont.resume(throwing: error)
        }
    }
}
