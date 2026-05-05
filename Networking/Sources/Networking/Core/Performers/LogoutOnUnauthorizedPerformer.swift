//
//  LogoutOnUnauthorizedPerformer.swift
//  Networking
//
//  Performer that fires the `LogoutSink` when the response is `.unauthorized`,
//  then delegates to the wrapped `next` performer (if any). The original
//  outcome is propagated unchanged.
//

import Foundation

public struct LogoutOnUnauthorizedPerformer: ResponsePerformer {
    private let sink: LogoutSink
    private let next: ResponsePerformer?

    public init(sink: LogoutSink, next: ResponsePerformer? = nil) {
        self.sink = sink
        self.next = next
    }

    public func perform(_ outcome: ResponseOutcome, context: RequestContext) async throws -> ResponseOutcome {
        if case .failure(let error) = outcome, case .unauthorized = error {
            await sink.notify()
        }
        if let next {
            return try await next.perform(outcome, context: context)
        }
        return outcome
    }
}
