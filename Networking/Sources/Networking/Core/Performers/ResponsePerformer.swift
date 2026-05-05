//
//  ResponsePerformer.swift
//  Networking
//
//  Runs after the URLSession call returns. Performers are composable: each
//  one can hold an inner `next` performer in its init and decide whether to
//  delegate to it. The client receives a single root performer; chains are
//  built by wrapping at construction time.
//
//  Examples:
//      LogoutOnUnauthorizedPerformer(
//          sink: NotificationLogoutSink(),
//          next: RequestTrackerPerformer(
//              logger: telemetry,
//              next: nil
//          )
//      )
//
//  Performers may transform the outcome (caching could replace `.failure`
//  with a stale-cached `.success`) or simply pass through after firing a
//  side effect (logout, telemetry).
//

import Foundation

public enum ResponseOutcome {
    case success(data: Data, response: HTTPURLResponse)
    case failure(NetworkingError)
}

public protocol ResponsePerformer {
    func perform(_ outcome: ResponseOutcome, context: RequestContext) async throws -> ResponseOutcome
}
