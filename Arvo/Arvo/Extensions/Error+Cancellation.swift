//
//  Error+Cancellation.swift
//  Arvo
//
//  Shared predicate for telling a cancelled `Task` / `URLSession` request
//  apart from a genuine failure. A cancelled view `.task` (or its cancelled
//  request) is not a real error — it must not surface a message or latch state.
//

import Foundation

extension Error {
    /// `true` when this error represents a cancelled task or URL request
    /// rather than a genuine failure.
    var isTaskCancellation: Bool {
        if self is CancellationError { return true }
        if let urlError = self as? URLError, urlError.code == .cancelled { return true }
        return false
    }
}
