//
//  OnboardingModels.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import Foundation
import DesignSystem

// MARK: - Onboarding Flow Type
public enum OnboardingFlowType {
    case unified           // Email-first OTP flow for both sign-in and sign-up
    case forgotPassword
    case onboarding        // Terms, referral, marketing, notifications — runs once after sign-up
    case verification      // KYC questions, starts at citizenship and ends at identity verification
}

// MARK: - Onboarding Step
public enum OnboardingStep: CaseIterable, Identifiable {
    case welcome
    case emailEntry     // NEW: Email-only input for unified flow
    case signIn
    case signUp
    case confirmCode
    case createAccount
    case phoneNumber    // KYC: Phone number for added security
    case citizenship    // KYC: Citizenship selection
    case employmentStatus
    case employmentDetails
    case employerAddress
    case workDetails
    case wealthSource
    case investmentAmount
    case verifyAccount
    case taxIdentificationNumber  // KYC: optional TIN sent on pre-screening
    case verifyIdentity
    case referralCode             // Pre-KYC: optional referral code redemption
    case marketingConsent         // Pre-KYC: marketing communications opt-in
    case notifications
    case loading
    case verified
    case forgotPassword
    case resetLinkSent
    case createPassword
    case termsAndConditions
    case residentialSituation
    case finalCheck

    public var id: String {
        switch self {
        case .welcome: return "welcome"
        case .emailEntry: return "emailEntry"
        case .signIn: return "signIn"
        case .signUp: return "signUp"
        case .confirmCode: return "confirmCode"
        case .createAccount: return "createAccount"
        case .phoneNumber: return "phoneNumber"
        case .citizenship: return "citizenship"
        case .employmentStatus: return "employmentStatus"
        case .employmentDetails: return "employmentDetails"
        case .employerAddress: return "employerAddress"
        case .workDetails: return "workDetails"
        case .wealthSource: return "wealthSource"
        case .investmentAmount: return "investmentAmount"
        case .verifyAccount: return "verifyAccount"
        case .taxIdentificationNumber: return "taxIdentificationNumber"
        case .verifyIdentity: return "verifyIdentity"
        case .referralCode: return "referralCode"
        case .marketingConsent: return "marketingConsent"
        case .notifications: return "notifications"
        case .loading: return "loading"
        case .verified: return "verified"
        case .forgotPassword: return "forgotPassword"
        case .resetLinkSent: return "resetLinkSent"
        case .createPassword: return "createPassword"
        case .termsAndConditions: return "termsAndConditions"
        case .residentialSituation: return "residentialSituation"
        case .finalCheck: return "finalCheck"
        }
    }
    
    public var title: String {
        switch self {
        case .welcome: return "Welcome to Arvo"
        case .emailEntry: return "Welcome to Arvo"
        case .signIn: return "Welcome to Arvo"
        case .signUp: return "Welcome to Arvo"
        case .confirmCode: return "Confirm Code"
        case .createAccount: return "Create an Account"
        case .phoneNumber: return "Phone Number for Added Security"
        case .citizenship: return "Tell us about your citizenship"
        case .employmentStatus: return "Tell us about your employment"
        case .employmentDetails: return "Employment Details"
        case .employerAddress: return "Confirm your employer's address"
        case .workDetails: return "Tell us about your work"
        case .wealthSource: return "What's your main source of funds?"
        case .investmentAmount: return "How much do you plan to invest in the next 12 months?"
        case .verifyAccount: return "Verify Address"
        case .taxIdentificationNumber: return "Add your Tax Identification Number"
        case .verifyIdentity: return "Verify Account"
        case .referralCode: return "Have a referral code?"
        case .marketingConsent: return "Stay in the loop"
        case .notifications: return "Allow Notifications"
        case .loading: return ""
        case .verified: return "Verification complete"
        case .forgotPassword: return "Forgot Password"
        case .resetLinkSent: return "Reset link sent"
        case .createPassword: return "Create password"
        case .termsAndConditions: return "Terms and Conditions"
        case .residentialSituation: return "Verify Account"
        case .finalCheck: return "Final Check"
        }
    }
    
    public var subtitle: String {
        switch self {
        case .welcome: return "Please sign in to continue"
        case .emailEntry: return ""
        case .signIn: return "Please sign in to continue"
        case .signUp: return "Create an Account"
        case .confirmCode: return ""
        case .createAccount: return ""
        case .phoneNumber: return "Your phone number will be used as an additional security measure to protect your account"
        case .citizenship: return ""
        case .employmentStatus: return "In order to open accounts for you, we're required to ask about your employment."
        case .employmentDetails: return "Please enter current employment details"
        case .employerAddress: return "Please confirm the address details of your employer to ensure we have accurate information"
        case .workDetails: return "Select your industry and enter your job title to help us understand your role."
        case .wealthSource: return "Please select the most relevant option."
        case .investmentAmount: return "Help us understand your investment goals by sharing your planned investment amount."
        case .verifyAccount: return "Financial regulations require us to verify your address before you can invest.\nThis helps protect your investment and allows us to register you as the legal owner of each property you invest in."
        case .taxIdentificationNumber: return "You can skip this step if it doesn't apply to you."
        case .verifyIdentity: return "Upload your passport"
        case .referralCode: return "Enter a code below to claim your bonus."
        case .marketingConsent: return "Get updates on new investment opportunities, product news, and important account information."
        case .notifications: return "Stay updated with real-time notifications about your investments, payouts, and important account activity."
        case .loading: return ""
        case .verified: return "Your identity has been successfully verified"
        case .forgotPassword: return "Please enter the email address you'd like your password reset information sent to"
        case .resetLinkSent: return "Please check email viktoria@plx.wtf and follow the instructions"
        case .createPassword: return ""
        case .termsAndConditions: return ""
        case .residentialSituation: return "Financial regulations require us to verify your address before you can invest.\nThis helps protect your investment and allows us to register you as the legal owner of each property you invest in.\n\nWhat is your current residential situation? This will help us speed up your verification!"
        case .finalCheck: return ""
        }
    }
    
    public var backgroundImage: String? {
        switch self {
        case .welcome: return "background"
        case .emailEntry: return "background"
        case .signIn: return "background"
        case .signUp: return "background"
        case .confirmCode: return "background"
        case .createAccount: return "background"
        case .phoneNumber: return "background"
        case .citizenship: return "background"
        case .employmentStatus: return "background"
        case .employmentDetails: return "background"
        case .employerAddress: return "background"
        case .workDetails: return "background"
        case .wealthSource: return "background"
        case .investmentAmount: return "background"
        case .verifyAccount: return "background"
        case .taxIdentificationNumber: return "background"
        case .verifyIdentity: return "background"
        case .referralCode: return "background"
        case .marketingConsent: return "background"
        case .notifications: return "background"
        case .loading: return "background"
        case .verified: return "background"
        case .forgotPassword: return "background"
        case .resetLinkSent: return "background"
        case .createPassword: return "background"
        case .termsAndConditions: return "background"
        case .residentialSituation: return "background"
        case .finalCheck: return "background"
        }
    }
}

// MARK: - Onboarding Data Models
public struct OnboardingUserData: Codable {
    // Personal Information
    public var firstName: String = ""
    public var lastName: String = ""
    public var email: String = ""
    public var phoneNumber: String = ""
    public var dateOfBirth: String = ""
    public var citizenship: String = ""
    public var citizenships: [String] = []
    public var residency: String = ""
    
    // Authentication
    public var password: String = ""
    public var confirmPassword: String = ""
    public var verificationCode: String = ""
    
    // Employment Information
    public var employmentStatus: String = ""
    public var employerName: String = ""
    public var countryOfEmployment: String = ""
    public var employerAddress: String = ""
    public var employmentIndustry: String = ""
    public var jobTitle: String = ""
    
    // Financial Information
    public var wealthSource: String = ""            // legacy single value (kept for back-compat)
    public var wealthSources: [String] = []         // multi-select titles, mapped to backend fundsSources
    public var wealthSourceDetails: String = ""     // free-text accompanying multi-select
    public var monthlyInvestmentAmount: String = ""
    public var taxIdentificationNumber: String = ""

    // Verification
    public var documentType: String = "Bank statement"
    public var isAddressVerified: Bool = false
    public var isIdentityVerified: Bool = false
    public var residentialSituation: String = ""
    public var termsAccepted: Bool = false

    // Pre-KYC
    public var referralCode: String = ""
    public var referralCodeApplied: Bool = false
    public var referralCodeError: String? = nil

    // Preferences
    public var marketingConsent: Bool = true
    public var notificationsEnabled: Bool = false

    public init() {}
}

// MARK: - Onboarding Configuration
public struct OnboardingConfiguration {
    public let flowType: OnboardingFlowType
    public let steps: [OnboardingStep]
    public let allowBackNavigation: Bool
    public let allowSkipSteps: Bool
    public let autoAdvanceOnCompletion: Bool
    
    public init(
        flowType: OnboardingFlowType,
        steps: [OnboardingStep]? = nil,
        allowBackNavigation: Bool = true,
        allowSkipSteps: Bool = false,
        autoAdvanceOnCompletion: Bool = true
    ) {
        self.flowType = flowType
        self.steps = steps ?? Self.defaultSteps(for: flowType)
        self.allowBackNavigation = allowBackNavigation
        self.allowSkipSteps = allowSkipSteps
        self.autoAdvanceOnCompletion = autoAdvanceOnCompletion
    }
    
    public static func defaultSteps(for flowType: OnboardingFlowType) -> [OnboardingStep] {
        switch flowType {
        case .unified:
            return [
                .emailEntry,
                .confirmCode,
                // After OTP verification, dynamically add .termsAndConditions if new user
                .notifications
            ]
        case .forgotPassword:
            return [
                .forgotPassword,
                .resetLinkSent,
                .createPassword
            ]
        case .onboarding:
            return [
                .termsAndConditions,
                .referralCode,
                .marketingConsent,
                .notifications
            ]
        case .verification:
            return [
                .citizenship,
                .employmentDetails,
                .employerAddress,
                .wealthSource,
                .taxIdentificationNumber,
                .verifyIdentity
            ]
        }
    }
    
    /// Get steps for social authentication (Apple/Google) - excludes confirmCode
    /// T&C is shown BEFORE notifications: legally required, must be accepted first.
    public static func socialAuthSteps() -> [OnboardingStep] {
        return [
            .emailEntry,
            .termsAndConditions,
            .notifications
        ]
    }

    /// Get steps for unified flow when user is new (after OTP verification)
    /// T&C is shown BEFORE notifications: legally required, must be accepted first.
    public static func unifiedNewUserSteps() -> [OnboardingStep] {
        return [
            .emailEntry,
            .confirmCode,
            .termsAndConditions,
            .notifications
        ]
    }

    /// Get steps for unified flow when user already exists (after OTP verification)
    public static func unifiedExistingUserSteps() -> [OnboardingStep] {
        return [
            .emailEntry,
            .confirmCode,
            .notifications
        ]
    }
}

// MARK: - Onboarding Actions
public enum OnboardingAction {
    case next
    case back
    case skip
    case close
    case resendCode
    case forgotPassword
    case signInWithGoogle
    case signInWithApple
    case allowNotifications
    case doThisLater
    case startVerification
    case enterManually
    case requestResetLink
    case backToLogin
    case submitPassword
    case cancelPassword
    case acceptTerms
    case applyReferralCode
}

// MARK: - Onboarding State
public enum OnboardingState: Equatable {
    case idle
    case loading
    case success
    case error(String)
}

// MARK: - Dropdown Options
public struct DropdownOption: Identifiable, Hashable, Sendable {
    public let id = UUID()
    public let title: String
    public let value: String
    
    public init(title: String, value: String) {
        self.title = title
        self.value = value
    }
}

// MARK: - Predefined Options
public extension DropdownOption {
    static let employmentStatusOptions: [DropdownOption] = [
        DropdownOption(title: "Employed", value: "employed"),
        DropdownOption(title: "Self-employed", value: "self_employed"),
        DropdownOption(title: "Unemployed", value: "unemployed"),
        DropdownOption(title: "Retired", value: "retired"),
        DropdownOption(title: "Student", value: "student")
    ]
    
    static let employmentIndustryOptions: [DropdownOption] = [
        DropdownOption(title: "Technology", value: "technology"),
        DropdownOption(title: "Finance", value: "finance"),
        DropdownOption(title: "Healthcare", value: "healthcare"),
        DropdownOption(title: "Education", value: "education"),
        DropdownOption(title: "Real Estate", value: "real_estate"),
        DropdownOption(title: "Manufacturing", value: "manufacturing"),
        DropdownOption(title: "Retail", value: "retail"),
        DropdownOption(title: "Other", value: "other")
    ]
    
    /// Mirrors `co.arvo.domain.kyc.model.FundsSource` from backend-core (9 values).
    /// Values are the backend enum strings exactly — sent as-is to /kyc/pre-screening.
    static let wealthSourceOptions: [DropdownOption] = [
        DropdownOption(title: "Employment Income", value: "EMPLOYMENT_INCOME"),
        DropdownOption(title: "Business Income", value: "BUSINESS_INCOME"),
        DropdownOption(title: "Investments", value: "INVESTMENTS"),
        DropdownOption(title: "Real Estate", value: "REAL_ESTATE"),
        DropdownOption(title: "Savings", value: "SAVINGS"),
        DropdownOption(title: "Inheritance / Gift", value: "INHERITANCE_GIFT"),
        DropdownOption(title: "Loan", value: "LOAN"),
        DropdownOption(title: "Sale of Assets", value: "SALE_OF_ASSETS"),
        DropdownOption(title: "Other", value: "OTHER")
    ]
    
    static let documentTypeOptions: [DropdownOption] = [
        DropdownOption(title: "Bank statement", value: "bank_statement"),
        DropdownOption(title: "Utility bill", value: "utility_bill"),
        DropdownOption(title: "Government ID", value: "government_id"),
        DropdownOption(title: "Passport", value: "passport")
    ]
    
    static let citizenshipOptions: [DropdownOption] = [
        DropdownOption(title: "United Arab Emirates", value: "AE"),
        DropdownOption(title: "United States", value: "US"),
        DropdownOption(title: "United Kingdom", value: "GB"),
        DropdownOption(title: "Germany", value: "DE"),
        DropdownOption(title: "France", value: "FR"),
        DropdownOption(title: "Canada", value: "CA"),
        DropdownOption(title: "Australia", value: "AU"),
        DropdownOption(title: "Other", value: "other")
    ]
    
    static let residentialSituationOptions: [DropdownOption] = [
        DropdownOption(title: "I own my own home", value: "own_home"),
        DropdownOption(title: "I am the registered tenant of a rental property", value: "registered_tenant"),
        DropdownOption(title: "I share my accommodation and I am not the registered tenant", value: "shared_not_registered"),
        DropdownOption(title: "I am staying in a hotel apartment for at least 3 month", value: "hotel_apartment"),
        DropdownOption(title: "I live in a company sponsored residence", value: "company_residence"),
        DropdownOption(title: "My residential situation not listened here", value: "not_listed")
    ]
}
