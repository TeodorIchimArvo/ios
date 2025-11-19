//
//  Profile.swift
//  Networking
//
//  Created by Farid Shabonov on 15.01.2025.
//

import Foundation

/// Profile model matching the new database schema
public struct Profile: Codable, Identifiable {
    public let id: UUID
    public let createdAt: Date?
    public let updatedAt: Date?
    public let kycState: KYCState?
    public let userId: UUID
    public let firstName: String?
    public let lastName: String?
    public let phonePrefix: String?
    public let phoneNumber: String?
    public let residency: UUID?
    public let birthdate: String?
    public let kycStatus: KYCStatus
    public let citizenship: UUID?
    public let investPerMonth: Decimal?
    public let employmentStatus: UUID?
    public let employmentIndustry: UUID?
    public let jobTitle: UUID?
    public let wealthSource: UUID?
    
    public enum CodingKeys: String, CodingKey {
        case id
        case createdAt = "created_at"
        case updatedAt = "updated_at"
        case kycState = "kyc_state"
        case userId = "user_id"
        case firstName = "first_name"
        case lastName = "last_name"
        case phonePrefix = "phone_prefix"
        case phoneNumber = "phone_number"
        case residency
        case birthdate
        case kycStatus = "kyc_status"
        case citizenship
        case investPerMonth = "invest_per_month"
        case employmentStatus = "employment_status"
        case employmentIndustry = "employment_industry"
        case jobTitle = "job_title"
        case wealthSource = "wealth_source"
    }
    
    public init(
        id: UUID,
        createdAt: Date?,
        updatedAt: Date?,
        kycState: KYCState?,
        userId: UUID,
        firstName: String?,
        lastName: String?,
        phonePrefix: String?,
        phoneNumber: String?,
        residency: UUID?,
        birthdate: String?,
        kycStatus: KYCStatus,
        citizenship: UUID?,
        investPerMonth: Decimal?,
        employmentStatus: UUID?,
        employmentIndustry: UUID?,
        jobTitle: UUID?,
        wealthSource: UUID?
    ) {
        self.id = id
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.kycState = kycState
        self.userId = userId
        self.firstName = firstName
        self.lastName = lastName
        self.phonePrefix = phonePrefix
        self.phoneNumber = phoneNumber
        self.residency = residency
        self.birthdate = birthdate
        self.kycStatus = kycStatus
        self.citizenship = citizenship
        self.investPerMonth = investPerMonth
        self.employmentStatus = employmentStatus
        self.employmentIndustry = employmentIndustry
        self.jobTitle = jobTitle
        self.wealthSource = wealthSource
    }
}

/// KYC State enum
public enum KYCState: String, Codable, CaseIterable {
    case unverified = "UNVERIFIED"
    case pending = "PENDING"
    case verified = "VERIFIED"
    case rejected = "REJECTED"
}

/// KYC Status enum (custom type)
public enum KYCStatus: String, Codable, CaseIterable {
    case unverified = "UNVERIFIED"
    case pending = "PENDING"
    case verified = "VERIFIED"
    case rejected = "REJECTED"
}
