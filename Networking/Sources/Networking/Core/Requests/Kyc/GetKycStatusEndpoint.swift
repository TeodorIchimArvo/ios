//
//  GetKycStatusEndpoint.swift
//  Networking
//

import Foundation

/// `GET /api/v2/kyc/status` — KYC and EDD status for the authenticated user.
/// Excludes Ondato redirect links and rejection reason codes.
/// `throttledUntil` is returned while `/api/v2/kyc/session` is temporarily throttled;
/// `edd.throttledUntil` is returned while `/api/v2/kyc/edd/session` is temporarily throttled.
public struct GetKycStatusEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/api/v2/kyc/status"
    public let method: HTTPMethod = .get
    public let authentication: AuthStrategy = .user

    public init() {}
}
