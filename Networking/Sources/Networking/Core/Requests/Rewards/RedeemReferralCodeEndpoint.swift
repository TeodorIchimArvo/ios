//
//  RedeemReferralCodeEndpoint.swift
//  Networking
//

import Foundation

public struct RedeemReferralCodeRequest: Encodable {
    public let code: String
    public init(code: String) { self.code = code }
}

public struct RedeemReferralCodeEndpoint: RequestType {
    public typealias Parameters = RedeemReferralCodeRequest

    public let api: API = .backendCore
    public let path = "/rewards/referral-code/redeem"
    public let method: HTTPMethod = .post
    public let authentication: AuthStrategy = .user
    public let parameters: RedeemReferralCodeRequest?

    public init(code: String) {
        self.parameters = RedeemReferralCodeRequest(code: code)
    }
}
