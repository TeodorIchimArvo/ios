//
//  PostKycStatusEndpoint.swift
//  Networking
//

import Foundation

/// `POST /api/v1/kyc/status` — mutating status endpoint introduced by the Sumsub
/// migration SDR. Backend may transition the user (create a Sumsub applicant,
/// refresh the SDK access token) and returns the current `state`, suggested
/// `action`, and (when applicable) a short-lived `sdk` block with an access
/// token for the Sumsub Mobile SDK. The client calls it:
///   1. to start verification,
///   2. to refresh an expired SDK token (from the SDK's expiration callback),
///   3. as a lightweight polling primitive after the SDK finishes.
///
/// This replaces the legacy Ondato `POST /api/v2/kyc/session` call entirely.
public struct PostKycStatusEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/api/v1/kyc/status"
    public let method: HTTPMethod = .post
    public let authentication: AuthStrategy = .user

    public init() {}
}
