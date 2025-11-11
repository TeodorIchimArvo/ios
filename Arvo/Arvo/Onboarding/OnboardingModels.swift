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
    case signUp
    case logIn
    case forgotPassword
    case verification
}

// MARK: - Onboarding Step
public enum OnboardingStep: CaseIterable, Identifiable {
    case welcome
    case signIn
    case signUp
    case confirmCode
    case createAccount
    case employmentStatus
    case employmentDetails
    case employerAddress
    case workDetails
    case wealthSource
    case investmentAmount
    case verifyAccount
    case verifyIdentity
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
        case .signIn: return "signIn"
        case .signUp: return "signUp"
        case .confirmCode: return "confirmCode"
        case .createAccount: return "createAccount"
        case .employmentStatus: return "employmentStatus"
        case .employmentDetails: return "employmentDetails"
        case .employerAddress: return "employerAddress"
        case .workDetails: return "workDetails"
        case .wealthSource: return "wealthSource"
        case .investmentAmount: return "investmentAmount"
        case .verifyAccount: return "verifyAccount"
        case .verifyIdentity: return "verifyIdentity"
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
        case .signIn: return "Welcome to Arvo"
        case .signUp: return "Welcome to Arvo"
        case .confirmCode: return "Confirm Code"
        case .createAccount: return "Create an Account"
        case .employmentStatus: return "Tell us about your employment"
        case .employmentDetails: return "Where are you employed?"
        case .employerAddress: return "Confirm your employer's address"
        case .workDetails: return "Tell us about your work"
        case .wealthSource: return "What's your main source of funds?"
        case .investmentAmount: return "How much do you plan to invest in the next 12 months?"
        case .verifyAccount: return "Verify Account"
        case .verifyIdentity: return "Verify Account"
        case .notifications: return "Turn on notifications"
        case .loading: return ""
        case .verified: return "Verified"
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
        case .signIn: return "Please sign in to continue"
        case .signUp: return "Create an Account"
        case .confirmCode: return ""
        case .createAccount: return ""
        case .employmentStatus: return "In order to open accounts for you, we're required to ask about your employment."
        case .employmentDetails: return "Please enter current employment details."
        case .employerAddress: return "Please confirm the address details of your employer to ensure we have accurate information."
        case .workDetails: return "Select your industry and enter your job title to help us understand your role."
        case .wealthSource: return "Please select the most relevant option."
        case .investmentAmount: return "Help us understand your investment goals by sharing your planned investment amount."
        case .verifyAccount: return ""
        case .verifyIdentity: return "Financial regulations require us to verify your identity before you can invest.\nThis helps protect your investment and allows us to register you as the legal owner of each property you invest in."
        case .notifications: return "Get the most out of Arvo by staying up to date with what's happening."
        case .loading: return ""
        case .verified: return "You have successfully verified your account"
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
        case .signIn: return "background"
        case .signUp: return "background"
        case .confirmCode: return "background"
        case .createAccount: return "background"
        case .employmentStatus: return "background"
        case .employmentDetails: return "background"
        case .employerAddress: return "background"
        case .workDetails: return "background"
        case .wealthSource: return "background"
        case .investmentAmount: return "background"
        case .verifyAccount: return "background"
        case .verifyIdentity: return "background"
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
    public var wealthSource: String = ""
    public var monthlyInvestmentAmount: String = ""
    
    // Verification
    public var documentType: String = "Bank statement"
    public var isAddressVerified: Bool = false
    public var isIdentityVerified: Bool = false
    public var residentialSituation: String = ""
    public var termsAccepted: Bool = false
    
    // Preferences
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
        case .signUp:
            return [
                .signUp,
                .confirmCode,
                .createAccount,
                .notifications,
                .termsAndConditions
            ]
        case .logIn:
            return [
                .signIn,
                .confirmCode,
                .notifications,
                .termsAndConditions
            ]
        case .forgotPassword:
            return [
                .forgotPassword,
                .resetLinkSent,
                .createPassword
            ]
        case .verification:
            return [
                .investmentAmount,
                .employmentStatus,
                .workDetails,
                .employmentDetails,
                .employerAddress,
                .wealthSource,
                .verifyIdentity,
                .residentialSituation,
                .verifyAccount,
                .finalCheck,
                .verified
            ]
        }
    }
    
    /// Get steps for social authentication (Apple/Google) - excludes confirmCode
    public static func socialAuthSteps(for flowType: OnboardingFlowType) -> [OnboardingStep] {
        switch flowType {
        case .signUp:
            return [
                .signUp,
                .createAccount,
                .notifications,
                .termsAndConditions
            ]
        case .logIn:
            return [
                .signIn,
                .notifications,
                .termsAndConditions
            ]
        default:
            return defaultSteps(for: flowType)
        }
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
}

// MARK: - Onboarding State
public enum OnboardingState: Equatable {
    case idle
    case loading
    case success
    case error(String)
}

// MARK: - Dropdown Options
public struct DropdownOption: Identifiable, Hashable {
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
    
    static let wealthSourceOptions: [DropdownOption] = [
        DropdownOption(title: "Employment Income", value: "employment"),
        DropdownOption(title: "Business Income", value: "business"),
        DropdownOption(title: "Investment Returns", value: "investment"),
        DropdownOption(title: "Inheritance", value: "inheritance"),
        DropdownOption(title: "Other", value: "other")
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
