//
//  GetMyRewardsEndpoint.swift
//  Networking
//

import Foundation

/// `GET /rewards/me` — returns the current user's available rewards balance,
/// expiry summary, referral codes, `redeemedReferralCode` flag, aggregated
/// referral grant counters, and the next unachieved milestone tier per
/// category.
public struct GetMyRewardsEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/rewards/me"
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user

    public init() {}
}
