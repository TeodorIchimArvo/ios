//
//  GetRewardsMilestonesEndpoint.swift
//  Networking
//

import Foundation

/// `GET /rewards/milestones` — returns every active milestone tier per
/// category (REFERRALS, PROPERTIES_INVESTED, CASH_INVESTED) with the
/// authenticated user's current progress and achieved status.
public struct GetRewardsMilestonesEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/rewards/milestones"
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user

    public init() {}
}
