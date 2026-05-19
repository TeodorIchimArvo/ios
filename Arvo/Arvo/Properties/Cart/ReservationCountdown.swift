import Foundation

/// Owns the per-second order-reservation countdown. Extracted from
/// `CheckoutViewModel` so the view model is not responsible for timer
/// mechanics. `@MainActor` so the tick / expire callbacks can mutate
/// `@Published` view-model state directly.
@MainActor
final class ReservationCountdown {
    private var task: Task<Void, Never>?

    /// Ticks once per second until `expiresAt`. `onTick` receives the whole
    /// seconds remaining; `onExpire` fires exactly once when it hits zero.
    /// Starting again cancels any previous run.
    func start(
        expiresAt: Date,
        onTick: @escaping (Int) -> Void,
        onExpire: @escaping () -> Void
    ) {
        task?.cancel()
        task = Task { [weak self] in
            while !Task.isCancelled {
                guard self != nil else { return }
                let remaining = Int(expiresAt.timeIntervalSinceNow.rounded(.down))
                if remaining <= 0 {
                    onExpire()
                    return
                }
                onTick(remaining)
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
        }
    }

    func cancel() {
        task?.cancel()
    }

    /// Pill copy: `10 min left` / `42 sec left` / `Expired`.
    static func displayText(secondsRemaining: Int) -> String {
        guard secondsRemaining > 0 else { return "Expired" }
        if secondsRemaining >= 60 {
            return "\(secondsRemaining / 60) min left"
        }
        return "\(secondsRemaining) sec left"
    }
}
