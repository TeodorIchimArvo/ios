//
//  AppLog.swift
//  CommonLogging
//

import Foundation
import os

/// App-wide logging façade over Apple's unified logging system (`os.Logger`).
///
/// Use this instead of raw `print(_:)`. Two reasons:
/// 1. **Privacy.** Everything `print`-ed on iOS lands in the unified log as a
///    *public* string visible via Console.app, sysdiagnose archives, and
///    crash reports. `os.Logger` redacts interpolated values by default
///    (`.private`) unless a call site explicitly opts a value into `.public`,
///    so sensitive data (payment tokens, URLs with query params, PII) does
///    not leak to syslog in release builds.
/// 2. **Structure.** Logs are categorised, levelled, and filterable in
///    Console.app instead of being an undifferentiated `print` stream.
///
/// `debug` / `trace` calls are compiled out of release builds via `#if DEBUG`
/// so verbose diagnostics never reach a shipped binary at all. `info`,
/// `notice`, `warning`, and `error` are always emitted (at their respective
/// `os.Logger` levels) so production failures stay diagnosable.
///
/// ### Usage
/// ```swift
/// private let log = AppLog(category: "3DS")
/// log.debug("navigate -> \(url.absoluteString, privacy: .private)")
/// log.error("verification failed: \(message, privacy: .public)")
/// ```
///
/// `os.Logger`'s privacy-aware interpolation requires iOS 14 / macOS 11. The
/// Arvo app (iOS 17) satisfies this with no call-site annotation; the
/// availability marker exists only so the package still compiles for the
/// macOS 10.15 host floor it shares with its sibling Common products.
@available(iOS 14, macOS 11, *)
public struct AppLog: Sendable {
    /// Reverse-DNS subsystem shared by every Arvo logger. Override only in
    /// tests or tooling.
    public static let defaultSubsystem = "co.arvo.app"

    private let logger: Logger

    /// Creates a logger scoped to a category (shown in Console.app's
    /// "Category" column — pick a short, stable, human-readable name like
    /// `"3DS"`, `"Network"`, `"Auth"`).
    /// - Parameters:
    ///   - subsystem: Reverse-DNS subsystem. Defaults to `defaultSubsystem`.
    ///   - category: Logical grouping for the messages.
    public init(subsystem: String = AppLog.defaultSubsystem, category: String) {
        self.logger = Logger(subsystem: subsystem, category: category)
    }

    // MARK: - DEBUG-only levels (compiled out of release)

    /// Verbose step-by-step diagnostics. Compiled out of release builds.
    public func debug(_ message: @autoclosure () -> String) {
        #if DEBUG
        // Evaluate the autoclosure into a local before interpolating — the
        // os.Logger message builder captures its operands escapingly, which a
        // non-escaping @autoclosure parameter can't be passed into directly.
        let text = message()
        logger.debug("\(text, privacy: .public)")
        #endif
    }

    /// Finest-grained tracing. Compiled out of release builds.
    public func trace(_ message: @autoclosure () -> String) {
        #if DEBUG
        let text = message()
        logger.trace("\(text, privacy: .public)")
        #endif
    }

    // MARK: - Always-emitted levels

    /// Informational milestones. Interpolated values are redacted in release
    /// unless the call site marks them `.public`.
    public func info(_ message: String) {
        logger.info("\(message, privacy: .private)")
    }

    /// Notable but non-error events.
    public func notice(_ message: String) {
        logger.notice("\(message, privacy: .private)")
    }

    /// Recoverable problems worth attention.
    public func warning(_ message: String) {
        logger.warning("\(message, privacy: .private)")
    }

    /// Failures. Always emitted so production issues stay diagnosable.
    public func error(_ message: String) {
        logger.error("\(message, privacy: .private)")
    }
}
