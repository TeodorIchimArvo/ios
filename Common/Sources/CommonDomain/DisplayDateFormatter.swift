import Foundation

/// Single source of truth for the app's `MMM d, yyyy` display date (e.g.
/// `May 28, 2026`).
///
/// Pinned to `en_US_POSIX`: `dateFormat` interprets its literal pattern in the
/// formatter's locale, so on a non-English device the system locale would
/// localise `MMM` into the user's language (e.g. `mai 28, 2026`), which does
/// not match the rendered design. `timeZone` is intentionally left at the
/// system default — wire-format timestamps are UTC, but rendering in the user's
/// local time zone is the right user-facing behaviour.
///
/// Lives in `CommonDomain` alongside `AmountFormatter` so every projection
/// formats dates one way instead of allocating its own `DateFormatter`.
public struct DisplayDateFormatter {
    private let formatter: DateFormatter

    public init() {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "MMM d, yyyy"
        self.formatter = formatter
    }

    public func string(from date: Date) -> String {
        formatter.string(from: date)
    }
}
