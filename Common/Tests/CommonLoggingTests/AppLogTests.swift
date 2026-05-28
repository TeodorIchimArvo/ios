//
//  AppLogTests.swift
//  CommonLoggingTests
//

import XCTest
@testable import CommonLogging

@available(iOS 14, macOS 11, *)
final class AppLogTests: XCTestCase {
    /// `os.Logger` has no readable buffer to assert against, so this is a
    /// smoke test: every level must be callable without trapping, and the
    /// `@autoclosure` debug/trace overloads must accept interpolated strings.
    func test_allLevels_doNotCrash() {
        let log = AppLog(category: "Test")
        log.trace("trace \(1)")
        log.debug("debug \(2)")
        log.info("info")
        log.notice("notice")
        log.warning("warning")
        log.error("error")
    }

    func test_defaultSubsystem_isArvoReverseDNS() {
        XCTAssertEqual(AppLog.defaultSubsystem, "co.arvo.app")
    }
}
