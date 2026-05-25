//
//  ResetKycApplicantEndpoint.swift
//  Networking
//

import Foundation

public struct ResetKycApplicantEndpoint: RequestType {
    public typealias Parameters = EmptyParameters

    public let api: API = .backendCore
    public let path = "/api/v1/kyc/applicant/reset"
    public let method: HTTPMethod = .post
    public let authentication: AuthStrategy = .user

    public init() {}
}
