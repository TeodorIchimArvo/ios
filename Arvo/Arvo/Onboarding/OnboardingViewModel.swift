//
//  OnboardingViewModel.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import Foundation
import SwiftUI
import Combine
import Networking
import Supabase
import Auth
import UIKit
import IdensicMobileSDK

@MainActor
public class OnboardingViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published public var configuration: OnboardingConfiguration
    @Published public var userData: OnboardingUserData
    @Published public var state: OnboardingState = .idle
    @Published public var currentStepIndex: Int = 0
    @Published public var errorMessage: String?
    @Published public var isRestoringProgress: Bool = false

    // MARK: - Resend Timer Properties (for unified flow)
    @Published public var resendCountdown: Int = 0
    @Published public var isNewUser: Bool = false
    private var resendTimer: Timer?

    /// In-flight verification task started by `handleStartVerification`.
    /// Kept so the view can cancel it on disappear and so a re-tap cancels
    /// the previous attempt instead of stacking two parallel pre-screens.
    private var verificationTask: Task<Void, Never>?

    // MARK: - Social Auth Data
    private var appleNameData: (givenName: String?, familyName: String?)? = nil

    // MARK: - Persistence Keys
    private var onboardingProgressKey: String {
        guard let userId = authService.currentUser?.id.uuidString else {
            return "onboarding_progress_step_index"
        }
        return "onboarding_progress_step_index_\(userId)"
    }
    
    private var onboardingUserDataKey: String {
        guard let userId = authService.currentUser?.id.uuidString else {
            return "onboarding_user_data"
        }
        return "onboarding_user_data_\(userId)"
    }

    // MARK: - Private Properties
    private var cancellables = Set<AnyCancellable>()
    private let authService = AuthService.shared
    private let googleSignInHelper = GoogleSignInHelper.shared
    private let edgeFunctionsService = EdgeFunctionsService.shared

    // MARK: - Computed Properties
    public var currentStep: OnboardingStep {
        guard currentStepIndex < configuration.steps.count else {
            return configuration.steps.last ?? .welcome
        }
        return configuration.steps[currentStepIndex]
    }

    public var isLastStep: Bool {
        currentStepIndex >= configuration.steps.count - 1
    }

    public var canGoBack: Bool {
        currentStepIndex > 0 && configuration.allowBackNavigation
    }

    // MARK: - Initialization
    public init(configuration: OnboardingConfiguration) {
        self.configuration = configuration
        self.userData = OnboardingUserData()
    }

    // MARK: - Public Methods

    /// Save onboarding progress to UserDefaults
    private func saveOnboardingProgress() {
        // Only save progress after authentication steps (signUp, signIn, confirmCode)
        let authSteps: [OnboardingStep] = [.signUp, .signIn, .confirmCode]

        if !authSteps.contains(currentStep) {
            print("💾 Saving onboarding progress: step \(currentStepIndex) (\(currentStep))")
            UserDefaults.standard.set(currentStepIndex, forKey: onboardingProgressKey)

            // Also save user data
            if let userDataEncoded = try? JSONEncoder().encode(userData) {
                UserDefaults.standard.set(userDataEncoded, forKey: onboardingUserDataKey)
            }
        }
    }

    /// Restore onboarding progress from UserDefaults
    private func restoreOnboardingProgress() {
        // Only restore if user is authenticated
        guard authService.isAuthenticated,
              let currentUserId = authService.currentUser?.id.uuidString else {
            // Clear any old data if user is not authenticated
            clearOldOnboardingData()
            return
        }
        
        let savedStepIndex = UserDefaults.standard.integer(forKey: onboardingProgressKey)

        // Only restore if we have a valid saved step
        if savedStepIndex > 0 {
            print("🔄 Restoring onboarding progress: step \(savedStepIndex) for user \(currentUserId)")
            isRestoringProgress = true
            currentStepIndex = savedStepIndex

            // Restore user data
            if let userDataData = UserDefaults.standard.data(forKey: onboardingUserDataKey),
               let restoredUserData = try? JSONDecoder().decode(OnboardingUserData.self, from: userDataData) {
                userData = restoredUserData
                print("✅ Restored user data from previous session for user \(currentUserId)")
            }

            // Reset the flag after view updates to allow view to update without animation
            DispatchQueue.main.async {
                self.isRestoringProgress = false
            }
        } else {
            // Clear any old data from previous users
            clearOldOnboardingData()
        }
    }
    
    /// Clear onboarding progress from previous users (not the current user)
    private func clearOldOnboardingData() {
        guard let currentUserId = authService.currentUser?.id.uuidString else {
            // If no user, clear all onboarding data
            UserDefaults.standard.removeObject(forKey: "onboarding_progress_step_index")
            UserDefaults.standard.removeObject(forKey: "onboarding_user_data")
            return
        }
        
        // Clear old keys that don't match current user
        let allKeys = UserDefaults.standard.dictionaryRepresentation().keys
        for key in allKeys {
            if key.starts(with: "onboarding_progress_step_index") && !key.contains(currentUserId) {
                UserDefaults.standard.removeObject(forKey: key)
                print("🗑️ Cleared old onboarding progress: \(key)")
            }
            if key.starts(with: "onboarding_user_data") && !key.contains(currentUserId) {
                UserDefaults.standard.removeObject(forKey: key)
                print("🗑️ Cleared old user data: \(key)")
            }
        }
    }

    /// Clear onboarding progress (called when onboarding is completed)
    private func clearOnboardingProgress() {
        print("🗑️ Clearing onboarding progress")
        UserDefaults.standard.removeObject(forKey: onboardingProgressKey)
        UserDefaults.standard.removeObject(forKey: onboardingUserDataKey)
    }

    /// Save profile data to backend using KYC edge functions
    private func saveProfileData() async {
        guard authService.currentUser != nil else {
            print("❌ No authenticated user found for profile creation")
            return
        }

        print("💾 Saving profile data via KYC endpoints")

            // Set display name in auth object if we have name data
            await updateAuthDisplayName()

        // Profile data is saved via KYC endpoints in saveProfileDataAtCurrentStep
        // This method is kept for compatibility but doesn't write to database directly
    }

    /// Extract phone prefix from phone number
    private func extractPhonePrefix(from phoneNumber: String) -> String {
        // Extract country code from phone number (e.g., +971 from +971501234567)
        if phoneNumber.hasPrefix("+") {
            let components = phoneNumber.components(separatedBy: " ")
            if components.count > 1 {
                return components[0]
            }
        }
        return "+971" // Default to UAE
    }

    /// Extract phone number without prefix
    private func extractPhoneNumber(from phoneNumber: String) -> String {
        // Remove country code and return just the number
        if phoneNumber.hasPrefix("+") {
            let components = phoneNumber.components(separatedBy: " ")
            if components.count > 1 {
                return components[1]
            }
            return String(phoneNumber.dropFirst()) // Remove + if no space
        }
        return phoneNumber
    }

    /// Validate sign-up data and proceed to next step
    private func validateAndProceedFromCreateAccount() async {
        // Set loading state - this will show loader on button
        await MainActor.run {
            self.state = .loading
        }

        // Check if user is already authenticated (social auth flow)
        let isAuthenticated = authService.isAuthenticated
        
        // For social auth (user already authenticated), skip password validation
        // Just save profile data directly
        if isAuthenticated {
            print("✅ User already authenticated (social auth), skipping password validation")
            do {
                // Convert country names/codes to dictionary IDs
                guard let residencyId = await findDictionaryValueId(by: userData.residency, in: "residency") else {
                    print("❌ Failed to find residency ID for: '\(userData.residency)'")
                    await MainActor.run {
                        self.state = .error("Invalid residency. Please select a valid country.")
                        self.showError("Invalid residency. Please select a valid country.")
                    }
                    return
                }
                
                guard let citizenshipId = await findDictionaryValueId(by: userData.citizenship, in: "citizenship") else {
                    print("❌ Failed to find citizenship ID for: '\(userData.citizenship)'")
                    await MainActor.run {
                        self.state = .error("Invalid citizenship. Please select a valid country.")
                        self.showError("Invalid citizenship. Please select a valid country.")
                    }
                    return
                }
                
                print("📋 Converting countries to dictionary IDs:")
                print("   - Residency: '\(userData.residency)' -> '\(residencyId)'")
                print("   - Citizenship: '\(userData.citizenship)' -> '\(citizenshipId)'")
                
                let updateRequest = UpdateProfileRequest(
                    firstName: userData.firstName,
                    lastName: userData.lastName,
                    phonePrefix: extractPhonePrefix(from: userData.phoneNumber),
                    phoneNumber: extractPhoneNumber(from: userData.phoneNumber),
                    residencyId: residencyId,
                    citizenshipId: citizenshipId,
                    birthdate: userData.dateOfBirth
                )
                try await edgeFunctionsService.updateProfile(updateRequest)
                print("✅ Profile data saved successfully")
                
                await MainActor.run {
                    self.state = .success
                    self.moveToNextStep()
                }
                return
            } catch {
                print("⚠️ Failed to save profile data: \(error.localizedDescription)")
                await MainActor.run {
                    self.state = .error("Failed to save profile data. Please try again.")
                    self.showError("Failed to save profile data. Please try again.")
                }
                return
            }
        }

        // For email sign-up, validate with password
        do {
            // Convert country names/codes to dictionary IDs for validation
            guard let residencyId = await findDictionaryValueId(by: userData.residency, in: "residency") else {
                print("❌ Failed to find residency ID for: '\(userData.residency)'")
                await MainActor.run {
                    self.state = .error("Invalid residency. Please select a valid country.")
                    self.showError("Invalid residency. Please select a valid country.")
                }
                return
            }
            
            guard let citizenshipId = await findDictionaryValueId(by: userData.citizenship, in: "citizenship") else {
                print("❌ Failed to find citizenship ID for: '\(userData.citizenship)'")
                await MainActor.run {
                    self.state = .error("Invalid citizenship. Please select a valid country.")
                    self.showError("Invalid citizenship. Please select a valid country.")
                }
                return
            }
            
            print("📋 Converting countries to dictionary IDs for validation:")
            print("   - Residency: '\(userData.residency)' -> '\(residencyId)'")
            print("   - Citizenship: '\(userData.citizenship)' -> '\(citizenshipId)'")
            
            let request = SignUpValidationRequest(
                email: userData.email,
                password: userData.password,
                firstName: userData.firstName,
                lastName: userData.lastName,
                phonePrefix: extractPhonePrefix(from: userData.phoneNumber),
                phoneNumber: extractPhoneNumber(from: userData.phoneNumber),
                residency: residencyId,
                country: citizenshipId, // Using citizenship as country
                birthdate: userData.dateOfBirth
            )

            let response = try await edgeFunctionsService.validateSignUp(request)

            if response.ok {
                print("✅ Sign-up validation successful")
                if let userPreview = response.userPreview {
                    print("   - User preview: \(userPreview.name) - \(userPreview.email)")
                }

                // Save profile data to backend (for social auth flows)
                do {
                    // Convert country names/codes to dictionary IDs
                    guard let residencyId = await findDictionaryValueId(by: userData.residency, in: "residency") else {
                        print("❌ Failed to find residency ID for: '\(userData.residency)'")
                        await MainActor.run {
                            self.state = .error("Invalid residency. Please select a valid country.")
                            self.showError("Invalid residency. Please select a valid country.")
                        }
                        return
                    }
                    
                    guard let citizenshipId = await findDictionaryValueId(by: userData.citizenship, in: "citizenship") else {
                        print("❌ Failed to find citizenship ID for: '\(userData.citizenship)'")
                        await MainActor.run {
                            self.state = .error("Invalid citizenship. Please select a valid country.")
                            self.showError("Invalid citizenship. Please select a valid country.")
                        }
                        return
                    }
                    
                    print("📋 Converting countries to dictionary IDs:")
                    print("   - Residency: '\(userData.residency)' -> '\(residencyId)'")
                    print("   - Citizenship: '\(userData.citizenship)' -> '\(citizenshipId)'")
                    
                    let updateRequest = UpdateProfileRequest(
                        firstName: userData.firstName,
                        lastName: userData.lastName,
                        phonePrefix: extractPhonePrefix(from: userData.phoneNumber),
                        phoneNumber: extractPhoneNumber(from: userData.phoneNumber),
                        residencyId: residencyId,
                        citizenshipId: citizenshipId,
                        birthdate: userData.dateOfBirth
                    )
                    try await edgeFunctionsService.updateProfile(updateRequest)
                    print("✅ Profile data saved successfully")
                } catch {
                    print("⚠️ Failed to save profile data: \(error.localizedDescription)")
                    // Continue anyway - validation passed
                }

                await MainActor.run {
                    self.state = .success
                    self.moveToNextStep()
                }
            } else {
                // Validation failed - show issues and prevent continuing
                var errorMessages: [String] = []
                if let issues = response.issues {
                    errorMessages = issues.map { "\($0.path): \($0.message)" }
                } else {
                    errorMessages = ["Validation failed. Please check your information."]
                }

                let errorMessage = errorMessages.joined(separator: "\n")
                print("❌ Sign-up validation failed: \(errorMessage)")

                await MainActor.run {
                    // Set to error state - this will re-enable the button
                    self.state = .error(errorMessage)
                    self.showError(errorMessage)
                    // Do NOT call moveToNextStep() - user must fix errors
                }
            }
        } catch {
            print("❌ Failed to validate sign-up: \(error.localizedDescription)")
            let errorMessage = "Failed to validate sign-up data. Please try again."

            await MainActor.run {
                // Set to error state - this will re-enable the button
                self.state = .error(errorMessage)
                self.showError(errorMessage)
                // Do NOT call moveToNextStep() - user must fix errors
            }
        }
    }

    /// Parse date from string
    private func parseDate(from dateString: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter.date(from: dateString)
    }
    
    /// Check if user is at least 18 years old
    private func isAgeValid() -> Bool {
        guard !userData.dateOfBirth.isEmpty else {
            return false
        }
        
        // Try parsing date in format "dd/MM/yyyy"
        guard let birthDate = parseDate(from: userData.dateOfBirth) else {
            // Try alternative format "yyyy-MM-dd" (backend format)
            let altFormatter = DateFormatter()
            altFormatter.dateFormat = "yyyy-MM-dd"
            guard let altBirthDate = altFormatter.date(from: userData.dateOfBirth) else {
                return false
            }
            return calculateAge(from: altBirthDate) >= 18
        }
        
        return calculateAge(from: birthDate) >= 18
    }
    
    /// Calculate age from birth date
    private func calculateAge(from birthDate: Date) -> Int {
        let calendar = Calendar.current
        let now = Date()
        let ageComponents = calendar.dateComponents([.year], from: birthDate, to: now)
        return ageComponents.year ?? 0
    }

    /// Parse investment amount from string
    private func parseInvestmentAmount(from amountString: String) -> Decimal? {
        // Remove currency symbols and parse to decimal
        let cleanAmount = amountString.replacingOccurrences(of: "[^0-9.]", with: "", options: .regularExpression)
        if let amount = Double(cleanAmount) {
            return Decimal(amount)
        }
        return nil
    }

    /// Parse employment status from string
    private func parseEmploymentStatus(from statusString: String) -> String {
        // Map UI values to database values
        switch statusString.lowercased() {
        case "employed": return "employed"
        case "self-employed": return "self_employed"
        case "unemployed": return "unemployed"
        case "retired": return "retired"
        case "student": return "student"
        default: return statusString
        }
    }

    /// Find dictionary value ID by value and dictionary type using edge functions
    private func findDictionaryValueId(by value: String, in dictionaryType: String) async -> String? {
        guard !value.isEmpty else { return nil }

        do {
            // Map dictionary type names to number codes based on backend enum
            let numberCode: Int? = {
                switch dictionaryType.lowercased() {
                case "employment_status": return 1
                case "job_title": return 2
                case "employment_industry": return 3
                case "country_of_employment": return 4
                case "wealth_source": return 5
                case "verify_account": return 6
                case "citizenship": return 7
                case "residency": return 8
                default: return nil
                }
            }()

            guard let code = numberCode else {
                print("⚠️ Unknown dictionary type: \(dictionaryType)")
            return nil
        }

            let values = try await edgeFunctionsService.getDictionaryValues(
                numberCode: code
            )

            // For wealth_source, map UI titles to actual backend dictionary values
            if dictionaryType.lowercased() == "wealth_source" {
                let titleToBackendValueMap: [String: String] = [
                    "Employment Income": "Salary",
                    "Business Income": "Business Income",
                    "Investment Returns": "Investment Income",
                    "Inheritance": "Inheritance",
                    "Other": "Savings" // Fallback to Savings if Other doesn't exist
                ]

                // Try to find by mapped backend value first
                if let backendValue = titleToBackendValueMap[value] {
                    let matchingValue = values.first { dictValue in
                        dictValue.value == backendValue ||
                        dictValue.shortValue == backendValue ||
                        dictValue.value.lowercased() == backendValue.lowercased() ||
                        dictValue.shortValue?.lowercased() == backendValue.lowercased()
                    }
                    if let found = matchingValue {
                        print("✅ Found dictionary value '\(value)' (mapped to backend value '\(backendValue)') in '\(dictionaryType)': \(found.id)")
                        return found.id
                    }
                }
            }
            
            // For citizenship and residency, map country names to dictionary values
            if dictionaryType.lowercased() == "citizenship" || dictionaryType.lowercased() == "residency" {
                // Try to find by mapped dictionary value first
                if let mappedValue = Self.mapCountryNameToDictionaryValue(value) {
                    let matchingValue = values.first { dictValue in
                        dictValue.value == mappedValue ||
                        dictValue.value.lowercased() == mappedValue.lowercased()
                    }
                    if let found = matchingValue {
                        print("✅ Found dictionary value '\(value)' (mapped to '\(mappedValue)') in '\(dictionaryType)': \(found.id)")
                        return found.id
                    }
                }
            }

            // For citizenship/residency, try to match country name parts
            if dictionaryType.lowercased() == "citizenship" || dictionaryType.lowercased() == "residency" {
                // Extract first word from country name (e.g., "Antigua" from "Antigua & Barbuda")
                let firstWord = value.components(separatedBy: CharacterSet(charactersIn: " &")).first?.lowercased() ?? value.lowercased()
                
                // Try to find by first word matching (e.g., "Antigua" matches "Antiguan")
                let matchingByFirstWord = values.first { dictValue in
                    let dictFirstWord = dictValue.value.components(separatedBy: " ").first?.lowercased() ?? dictValue.value.lowercased()
                    return dictFirstWord.hasPrefix(firstWord) || firstWord.hasPrefix(dictFirstWord)
                }
                
                if let found = matchingByFirstWord {
                    print("✅ Found dictionary value '\(value)' (matched by first word) in '\(dictionaryType)': \(found.id)")
                    return found.id
                }
            }
            
            // Find matching value (case-insensitive) - try exact match, then partial match
            let matchingValue = values.first { dictValue in
                dictValue.value.lowercased() == value.lowercased() ||
                dictValue.shortValue?.lowercased() == value.lowercased() ||
                dictValue.value.lowercased().contains(value.lowercased()) ||
                value.lowercased().contains(dictValue.value.lowercased())
            }

            if let found = matchingValue {
                print("✅ Found dictionary value '\(value)' in '\(dictionaryType)': \(found.id)")
                return found.id
            } else {
                print("⚠️ Dictionary value '\(value)' not found in '\(dictionaryType)'")
                print("   - Available values: \(values.map { $0.value }.joined(separator: ", "))")
                return nil
            }
        } catch {
            print("❌ Failed to find dictionary value '\(value)' in '\(dictionaryType)': \(error.localizedDescription)")
            return nil
        }
    }

    /// Update the auth object's display name with user's first and last name
    private func updateAuthDisplayName() async {
        guard !userData.firstName.isEmpty || !userData.lastName.isEmpty else {
            print("📝 No name data available to set display name")
            return
        }

        let displayName = "\(userData.firstName) \(userData.lastName)".trimmingCharacters(in: .whitespaces)

        do {
            // Update the user's metadata with display name
            try await authService.updateUserMetadata(
                displayName: displayName,
                firstName: userData.firstName,
                lastName: userData.lastName
            )
        } catch {
            print("❌ Failed to update auth display name: \(error.localizedDescription)")
            // Don't throw error here to avoid breaking onboarding flow
        }
    }
    public func startOnboarding() {
        state = .idle
        errorMessage = nil

        // Clear old data from previous users first
        clearOldOnboardingData()

        // Try to restore progress for current user, otherwise start from beginning
        restoreOnboardingProgress()

        // If no progress was restored, start from beginning
        if currentStepIndex == 0 {
            userData = OnboardingUserData()
        }

        // Clear any pending error timers
        DispatchQueue.main.async {
            self.errorMessage = nil
            self.state = .idle
        }
    }

    public func handleAction(_ action: OnboardingAction) {
        switch action {
        case .next:
            handleNext()
        case .back:
            handleBack()
        case .skip:
            handleSkip()
        case .close:
            handleClose()
        case .resendCode:
            handleResendCode()
        case .forgotPassword:
            handleForgotPassword()
        case .signInWithGoogle:
            handleSocialSignIn(provider: .google)
        case .signInWithApple:
            handleSocialSignIn(provider: .apple)
        case .allowNotifications:
            handleAllowNotifications()
        case .doThisLater:
            handleDoThisLater()
        case .startVerification:
            handleStartVerification()
        case .enterManually:
            handleEnterManually()
        case .requestResetLink:
            handleRequestResetLink()
        case .backToLogin:
            handleBackToLogin()
        case .submitPassword:
            handleSubmitPassword()
        case .cancelPassword:
            handleCancelPassword()
        case .acceptTerms:
            handleAcceptTerms()
        case .applyReferralCode:
            handleApplyReferralCode()
        }
    }

    public func updateUserData<T>(_ keyPath: WritableKeyPath<OnboardingUserData, T>, value: T) {
        userData[keyPath: keyPath] = value
    }

    public func removeWealthSource(_ title: String) {
        userData.wealthSources.removeAll { $0 == title }
    }

    /// Whether the citizenship at `index` is on the server-authoritative
    /// blocked-countries list. Returns `false` for empty slots and out-of-range
    /// indices so callers can ask about a secondary slot without bounds checks.
    public func isCitizenshipBlocked(at index: Int, countryService: CountryService = .shared) -> Bool {
        guard index < userData.citizenships.count else { return false }
        let name = userData.citizenships[index]
        guard !name.isEmpty else { return false }
        return countryService.isBlocked(countryName: name)
    }

    public func skipTaxIdentificationNumber() {
        userData.taxIdentificationNumber = ""
        handleAction(.next)
    }

    private func handleAcceptTerms() {
        state = .loading
        Task { [weak self] in
            guard let self else { return }
            do {
                _ = try await self.edgeFunctionsService.acceptTerms()
                print("✅ Terms accepted on backend")
                await MainActor.run {
                    self.userData.termsAccepted = true
                    self.state = .idle
                    self.moveToNextStep()
                }
            } catch {
                print("⚠️ Failed to accept terms: \(error.localizedDescription)")
                await MainActor.run {
                    self.state = .idle
                    self.showError("Could not record Terms acceptance. Please try again.")
                }
            }
        }
    }

    private func handleApplyReferralCode() {
        let code = userData.referralCode.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !code.isEmpty else { return }
        state = .loading
        Task { [weak self] in
            guard let self else { return }
            do {
                _ = try await self.edgeFunctionsService.redeemReferralCode(code)
                print("✅ Referral code applied: \(code)")
                await MainActor.run {
                    self.userData.referralCodeApplied = true
                    self.userData.referralCodeError = nil
                    self.state = .idle
                }
            } catch {
                print("⚠️ Referral redeem failed: \(error.localizedDescription)")
                await MainActor.run {
                    self.userData.referralCodeApplied = false
                    self.userData.referralCodeError = "Wrong referral code"
                    self.state = .idle
                }
            }
        }
    }

    public func validateCurrentStep() -> Bool {
        switch currentStep {
        case .welcome:
            return true // Welcome step doesn't require validation
        case .emailEntry:
            return !userData.email.isEmpty && isValidEmail(userData.email)
        case .signIn:
            return !userData.email.isEmpty && !userData.password.isEmpty
        case .signUp:
            return !userData.email.isEmpty && !userData.password.isEmpty && isPasswordValid()
        case .confirmCode:
            return userData.verificationCode.count == 6
        case .createAccount:
            // Basic field validation
            guard !userData.firstName.isEmpty &&
                  !userData.lastName.isEmpty &&
                  !userData.email.isEmpty &&
                  !userData.phoneNumber.isEmpty &&
                  !userData.dateOfBirth.isEmpty &&
                  !userData.citizenship.isEmpty &&
                  !userData.residency.isEmpty else {
                return false
            }
            
            // Phone number validation (must contain digits only, minimum length)
            let phoneDigits = userData.phoneNumber.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
            guard phoneDigits.count >= 7 else {
                return false
            }
            
            // Age validation (must be 18 or older)
            guard isAgeValid() else {
                return false
            }
            
            return true
        case .phoneNumber:
            return true // Optional - can skip with "Do this later"
        case .citizenship:
            let nonEmpty = userData.citizenships.enumerated()
                .filter { !$1.isEmpty }
            guard !nonEmpty.isEmpty else { return false }
            // Allow Next as long as at least one selected citizenship is on the
            // supported list (matches Figma 425:122617 — primary can be blocked
            // if the user adds a supported secondary).
            return nonEmpty.contains(where: { !isCitizenshipBlocked(at: $0.offset) })
        case .employmentStatus:
            return !userData.employmentStatus.isEmpty
        case .employmentDetails:
            return !userData.employmentStatus.isEmpty
        case .employerAddress:
            return !userData.employerAddress.isEmpty
        case .workDetails:
            return !userData.employmentIndustry.isEmpty && !userData.jobTitle.isEmpty
        case .wealthSource:
            return !userData.wealthSources.isEmpty
        case .investmentAmount:
            return !userData.monthlyInvestmentAmount.isEmpty
        case .verifyAccount, .verifyIdentity:
            return true // These are optional steps
        case .taxIdentificationNumber:
            return true // Optional per changelog
        case .referralCode:
            // Apply is gated on non-empty code unless already applied; Continue is always allowed after apply.
            return userData.referralCodeApplied || !userData.referralCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .marketingConsent:
            return true // Always allowed; consent stored as toggle state
        case .notifications:
            return true // This is optional
        case .loading, .verified:
            return true // These steps don't require validation
        case .forgotPassword:
            return !userData.email.isEmpty && isValidEmail(userData.email)
        case .resetLinkSent:
            return true // This step doesn't require validation
        case .createPassword:
            return !userData.password.isEmpty &&
                   !userData.confirmPassword.isEmpty &&
                   userData.password == userData.confirmPassword &&
                   isPasswordValid()
        case .termsAndConditions:
            return true // User must accept by clicking Accept button
        case .residentialSituation:
            return true // Optional - can skip with "Do this later"
        case .finalCheck:
            return true // User must confirm by clicking Confirm button
        }
    }

    // MARK: - Private Methods
    private func handleNext() {
        print("🔄 OnboardingViewModel - handleNext called")
        print("   - Current step: \(currentStep)")
        print("   - Current step index: \(currentStepIndex)")
        print("   - Is last step: \(isLastStep)")
        print("   - Total steps: \(configuration.steps.count)")

        guard validateCurrentStep() else {
            // Provide specific error messages based on step
            if currentStep == .createAccount {
                // Check specific validation issues
                let phoneDigits = userData.phoneNumber.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
                if phoneDigits.count < 7 {
                    showError("Please enter a valid phone number")
                } else if !isAgeValid() {
                    showError("You must be at least 18 years old to continue")
                } else {
                    showError("Please fill in all required fields")
                }
            } else {
                showError("Please fill in all required fields")
            }
            return
        }

        // Handle authentication for sign-in and sign-up steps
        if currentStep == .emailEntry {
            print("   - Handling email entry (unified flow)")
            handleEmailEntry()
        } else if currentStep == .signIn {
            print("   - Handling sign in")
            handleSignIn()
        } else if currentStep == .signUp {
            print("   - Handling sign up")
            handleSignUp()
        } else if currentStep == .confirmCode {
            print("   - Handling confirm code")
            handleConfirmCode()
        } else if currentStep == .createAccount {
            print("   - Validating sign-up data before proceeding")
            Task {
                await validateAndProceedFromCreateAccount()
            }
        } else if currentStep == .verifyIdentity {
            // For verifyIdentity step, only allow progression if verification is complete
            if userData.isIdentityVerified {
                print("   - Identity verified, moving to next step")
                moveToNextStep()
            } else {
                print("   - Identity verification not complete, cannot proceed")
                showError("Please complete identity verification before continuing")
            }
        } else if currentStep == .verifyAccount {
            // For verifyAccount step, only allow progression if verification is complete
            if userData.isAddressVerified {
                print("   - Address verified, moving to next step")
                moveToNextStep()
            } else {
                print("   - Address verification not complete, cannot proceed")
                showError("Please complete address verification before continuing")
            }
        } else if isLastStep {
            print("   - Completing onboarding (last step)")
            completeOnboarding()
        } else {
            print("   - Moving to next step")
            moveToNextStep()
        }
    }

    private func handleBack() {
        guard canGoBack else { return }

        // Dismiss keyboard when going back
        dismissKeyboard()

        withAnimation(.easeInOut(duration: 0.3)) {
            currentStepIndex = max(0, currentStepIndex - 1)

            // Auto-skip employer address backwards for non-employed statuses
            if currentStepIndex > 0,
               currentStepIndex < configuration.steps.count,
               configuration.steps[currentStepIndex] == .employerAddress {
                let status = userData.employmentStatus
                if status == "Retired" || status == "Student" || status == "Unemployed" {
                    print("   ⏭ Skipping employerAddress back (status: \(status))")
                    currentStepIndex = max(0, currentStepIndex - 1)
                }
            }
        }
    }

    private func handleSkip() {
        guard configuration.allowSkipSteps else { return }

        if isLastStep {
            completeOnboarding()
        } else {
            moveToNextStep()
        }
    }

    private func handleClose() {
        // Handle close action - dismiss the onboarding and return to the main app
        OnboardingManager.shared.dismissOnboarding()
    }

    private func handleResendCode() {
        print("📧 OnboardingViewModel - Resending email confirmation to: \(userData.email)")
        state = .loading

        Task {
            do {
                // Resend email confirmation
                try await authService.resendEmailConfirmation(email: userData.email)
                print("✅ Email confirmation resent successfully")
                state = .success
                showError("Confirmation email sent successfully. Please check your email and click the confirmation link.")
            } catch {
                print("❌ Failed to resend email confirmation: \(error.localizedDescription)")
                let errorMessage = authService.extractErrorMessage(from: error)
                state = .error(errorMessage)
                showError(errorMessage)
            }
        }
    }

    private func handleForgotPassword() {
        // Switch to forgot password flow
        configuration = OnboardingConfiguration(flowType: .forgotPassword)
        currentStepIndex = 0
        errorMessage = nil
        state = .idle
    }

    private func handleSocialSignIn(provider: SocialProvider) {
        print("🔄 OnboardingViewModel - handleSocialSignIn called with provider: \(provider == .apple ? "Apple" : "Google")")
        state = .loading

        Task {
            do {
                let response: Session
                var capturedAppleName: (givenName: String?, familyName: String?)? = nil

                switch provider {
                case .google:
                    print("🔄 OnboardingViewModel - Starting Google sign in...")
                    response = try await googleSignInHelper.signIn()
                    print("✅ OnboardingViewModel - Google sign in successful: \(response.user.email ?? "No email")")
                case .apple:
                    print("🔄 OnboardingViewModel - Starting Apple sign in...")
                    response = try await authService.signInWithApple()

                    // Get Apple name and email data after signing in (captured during sign-in)
                    let appleNameData = await authService.getAppleNameData()
                    let appleEmail = await authService.getAppleEmail()
                    capturedAppleName = appleNameData
                    print("🍎 OnboardingViewModel - Captured Apple name data: givenName=\(appleNameData?.givenName ?? "nil"), familyName=\(appleNameData?.familyName ?? "nil")")
                    print("🍎 OnboardingViewModel - Captured Apple email: \(appleEmail ?? "nil")")

                    print("✅ OnboardingViewModel - Apple sign in successful")
                    print("   - User ID: \(response.user.id)")
                    print("   - Email: \(response.user.email ?? "No email")")
                    print("   - Email confirmed: \(response.user.emailConfirmedAt != nil)")
                }

                // Capture email for pre-filling (before MainActor block)
                let emailToPreFill: String?
                if provider == .apple {
                    let appleEmail = await authService.getAppleEmail()
                    emailToPreFill = appleEmail ?? response.user.email
                } else {
                    emailToPreFill = response.user.email
                }

                // Check profile completion for social auth flows
                var profileComplete = false
                if self.configuration.flowType == .unified {
                    do {
                        let profileCheck = try await self.edgeFunctionsService.checkProfileInitData()
                        profileComplete = profileCheck.isProfileComplete
                        print("📋 OnboardingViewModel - Profile check result: isComplete=\(profileComplete)")
                        
                        // If profile exists but incomplete, pre-fill with existing data
                        if let profile = profileCheck.profile, !profileComplete {
                            print("📋 OnboardingViewModel - Pre-filling with existing profile data")
                            if let firstName = profile.firstName, !firstName.isEmpty {
                                self.userData.firstName = firstName
                            }
                            if let lastName = profile.lastName, !lastName.isEmpty {
                                self.userData.lastName = lastName
                            }
                            if let email = profile.email, !email.isEmpty {
                                self.userData.email = email
                            }
                            if let phonePrefix = profile.phonePrefix, !phonePrefix.isEmpty {
                                // Combine prefix and number if both exist
                                let phoneNumber = profile.phoneNumber ?? ""
                                self.userData.phoneNumber = phonePrefix + phoneNumber
                            }
                            if let birthdate = profile.birthdate, !birthdate.isEmpty {
                                self.userData.dateOfBirth = birthdate
                            }
                            if let residencyId = profile.residencyId, !residencyId.isEmpty {
                                self.userData.residency = residencyId
                            }
                            if let citizenshipId = profile.citizenshipId, !citizenshipId.isEmpty {
                                self.userData.citizenship = citizenshipId
                            }
                        }
                    } catch {
                        print("⚠️ OnboardingViewModel - Failed to check profile: \(error.localizedDescription)")
                        // Continue with createAccount step if check fails
                        profileComplete = false
                    }
                }

                // Ensure UI updates happen on main thread
                await MainActor.run {
                    print("🔄 OnboardingViewModel - Updating UI on main thread")
                    print("   - Flow type: \(self.configuration.flowType)")
                    print("   - Onboarding completed: \(OnboardingManager.shared.onboardingCompleted)")
                    print("   - Profile complete: \(profileComplete)")
                    self.state = .success

                    // Check if user has already completed onboarding or profile is complete
                    if OnboardingManager.shared.onboardingCompleted || profileComplete {
                        // User has completed onboarding before or profile is complete - finish
                        print("🔄 OnboardingViewModel - User already completed or profile complete, completing onboarding")
                        self.completeOnboarding()
                    } else {
                        // Profile incomplete - show T&C step
                        print("🔄 OnboardingViewModel - Profile incomplete, showing termsAndConditions step")

                        // Store Apple name data for pre-filling
                        if provider == .apple, let appleName = capturedAppleName {
                            self.appleNameData = appleName
                            print("🍎 OnboardingViewModel - Stored Apple name data")
                        }

                        // Pre-fill user data with Apple name if available
                        if let appleName = capturedAppleName {
                            if let givenName = appleName.givenName, !givenName.isEmpty, self.userData.firstName.isEmpty {
                                self.userData.firstName = givenName
                                print("🍎 OnboardingViewModel - Pre-filled firstName: \(givenName)")
                            }
                            if let familyName = appleName.familyName, !familyName.isEmpty, self.userData.lastName.isEmpty {
                                self.userData.lastName = familyName
                                print("🍎 OnboardingViewModel - Pre-filled lastName: \(familyName)")
                            }
                        }

                        // Pre-fill email (only if not already filled from profile)
                        if let email = emailToPreFill, !email.isEmpty, self.userData.email.isEmpty {
                            self.userData.email = email
                            print("📧 OnboardingViewModel - Pre-filled email: \(email)")
                        }

                        // Create new configuration without confirmCode
                        let socialAuthSteps = OnboardingConfiguration.socialAuthSteps()
                        self.configuration = OnboardingConfiguration(
                            flowType: .unified,
                            steps: socialAuthSteps,
                            allowBackNavigation: self.configuration.allowBackNavigation,
                            allowSkipSteps: self.configuration.allowSkipSteps,
                            autoAdvanceOnCompletion: self.configuration.autoAdvanceOnCompletion
                        )

                        // Jump to T&C step (legally required, must be accepted before continuing)
                        if let tcIndex = self.configuration.steps.firstIndex(of: .termsAndConditions) {
                            print("🔄 OnboardingViewModel - Updated configuration, jumping to T&C at index \(tcIndex)")
                            self.currentStepIndex = tcIndex
                            self.state = .idle
                        } else {
                            // Fallback: just move to next step
                            print("🔄 OnboardingViewModel - T&C not found, moving to next step")
                            self.moveToNextStep()
                        }
                    }
                }
            } catch {
                print("❌ OnboardingViewModel - Social sign in failed")
                print("   - Error: \(error)")
                print("   - Error type: \(type(of: error))")
                if let nsError = error as NSError? {
                    print("   - Error domain: \(nsError.domain)")
                    print("   - Error code: \(nsError.code)")
                    print("   - Error userInfo: \(nsError.userInfo)")
                }

                let errorMessage = authService.extractErrorMessage(from: error)
                print("   - User-friendly error: \(errorMessage)")

                await MainActor.run {
                    self.state = .error(errorMessage)
                    self.showError(errorMessage)
                }
            }
        }
    }

    /// Check notification permission and either show the notifications step or complete onboarding
    private func checkNotificationPermissionAndProceed(isNewUser: Bool) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                if settings.authorizationStatus == .authorized {
                    // Already have permission - skip notifications step
                    print("🔔 Notifications already authorized, skipping notifications step")
                    if isNewUser {
                        self.moveToNextStep()
                    } else {
                        self.completeOnboarding()
                    }
                } else {
                    // No permission yet - show notifications step
                    print("🔔 Notifications not authorized, showing notifications step")
                    if isNewUser {
                        // Already at notifications step from the jump above
                    } else {
                        // Existing user - update config to include notifications step
                        let existingUserSteps = OnboardingConfiguration.unifiedExistingUserSteps()
                        self.configuration = OnboardingConfiguration(
                            flowType: .unified,
                            steps: existingUserSteps,
                            allowBackNavigation: self.configuration.allowBackNavigation,
                            allowSkipSteps: self.configuration.allowSkipSteps,
                            autoAdvanceOnCompletion: self.configuration.autoAdvanceOnCompletion
                        )
                        if let notifIndex = self.configuration.steps.firstIndex(of: .notifications) {
                            print("🔄 Jumping to notifications at index \(notifIndex)")
                            self.currentStepIndex = notifIndex
                        } else {
                            self.completeOnboarding()
                        }
                    }
                }
            }
        }
    }

    private func handleAllowNotifications() {
        // Request notification permissions
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                self.userData.notificationsEnabled = granted
                self.moveToNextStep()
            }
        }
    }

    private func handleDoThisLater() {
        print("🔄 OnboardingViewModel - handleDoThisLater called")
        print("   - Current step: \(currentStep)")
        print("   - Flow type: \(configuration.flowType)")

        // For notifications step in regular onboarding, just move to next step
        if currentStep == .notifications {
            print("   - Notifications step: moving to next step")
            moveToNextStep()
        } else if currentStep == .phoneNumber || currentStep == .investmentAmount {
            // For skippable verification steps, just move to next step
            print("   - Skippable verification step: moving to next step")
            moveToNextStep()
        } else if configuration.flowType == .verification {
            // For verification flow (identity/address), dismiss the view.
            // Suppress all KYC UI for this session so the user isn't nagged
            // immediately after they just said "do this later".
            print("   - Verification flow: suppressing KYC UI, completing onboarding")
            VerificationBannerManager.shared.suppressUntilNextLaunch()
            completeOnboarding()
        } else {
            // For other steps, move to next step
            print("   - Other step: moving to next step")
        moveToNextStep()
        }
    }

    /// Cancel any in-flight verification task and force state back to idle.
    /// Safe to call multiple times; cheap when no task is running.
    public func cancelInFlightVerification() {
        verificationTask?.cancel()
        verificationTask = nil
        if case .loading = state {
            state = .idle
        }
    }

    private func handleStartVerification() {
        // Re-tap cancels the previous attempt so a stalled `postKycStatus`
        // doesn't keep state pinned to `.loading` after the user comes back.
        verificationTask?.cancel()
        state = .loading

        verificationTask = Task {
            do {
                switch currentStep {
                case .verifyIdentity:
                    // 1. Snapshot the current applicant status. `postKycStatus` is
                    //    now the single mutating-and-reading endpoint introduced by
                    //    the Sumsub migration SDR — backend may transition state
                    //    and / or mint an SDK access token in the same response.
                    print("🔐 Snapshotting KYC status…")
                    let snapshot = try await edgeFunctionsService.postKycStatus()
                    print("✅ Current KYC state: \(snapshot.state) action: \(snapshot.action ?? "-")")

                    // 2. Already-verified states — treat as success and advance the
                    //    onboarding step. `.pendingEdd` still counts as "user-side
                    //    KYC done"; manual review happens in the background.
                    switch snapshot.applicantStatus {
                    case .approved, .pendingEdd:
                        print("✅ Already verified (\(snapshot.state)) — advancing step")
                        await MainActor.run {
                            self.userData.isIdentityVerified = true
                            self.state = .success
                            VerificationBannerManager.shared.dispatchUI(for: snapshot)
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                self.moveToNextStep()
                            }
                        }
                        return

                    // 3. Non-startable states — surface the matching sheet/popup
                    //    and do NOT open the SDK. Backend would refuse anyway.
                    case .kycRejected, .eddRejected, .frozen,
                         .reVerificationRequired, .additionalVerificationRequired:
                        await MainActor.run {
                            self.state = .idle
                            VerificationBannerManager.shared.dispatchUI(for: snapshot)
                        }
                        return

                    default:
                        break
                    }

                    // 4. Submit pre-screening when the applicant hasn't passed it yet.
                    //    For `KYC_IN_PROGRESS` / `EDD_REQUIRED` / `PENDING_EDD` the
                    //    backend returns 409 on pre-screening but the follow-up
                    //    postKycStatus call still mints a fresh SDK token.
                    let needsPreScreening = snapshot.applicantStatus == .notStarted
                        || snapshot.applicantStatus == .draft
                        || snapshot.applicantStatus == .termsAccepted
                        || snapshot.applicantStatus == .preScreeningRequired
                        || snapshot.applicantStatus == .preScreeningFailed
                        || snapshot.applicantStatus == nil
                    if snapshot.applicantStatus == nil {
                        print("⚠️ Unknown KYC state '\(snapshot.state)' — attempting pre-screening path")
                    }
                    if needsPreScreening {
                        let preScreening = buildPreScreeningRequest()
                        let didBlock = await submitPreScreening(preScreening, acceptTermsIfNeeded: true)
                        if didBlock { return }
                    }

                    // 5. Request a fresh SDK access token. Mirrors Android's
                    //    `RequestKycSdkSessionUseCase` — backend mints a new
                    //    short-lived token only when the action authorises it.
                    print("🔐 Requesting Sumsub SDK session...")
                    let sdkResult = try await edgeFunctionsService.postKycStatus()
                    print("✅ Got post-prescreening status — state: \(sdkResult.state) action: \(sdkResult.action ?? "-")")

                    guard let accessToken = sdkResult.sdk?.accessToken,
                          !accessToken.isEmpty,
                          sdkResult.typedAction?.requiresSdk == true else {
                        print("ℹ️ Backend did not authorise opening the SDK (action=\(sdkResult.action ?? "nil"), sdk=\(sdkResult.sdk == nil ? "nil" : "present")) — surfacing matching UI")
                        await MainActor.run {
                            self.state = .idle
                            VerificationBannerManager.shared.dispatchUI(for: sdkResult)
                        }
                        return
                    }

                    // 6. Launch Sumsub Mobile SDK.
                    await MainActor.run {
                        self.launchSumsubMobileSDK(accessToken: accessToken)
                    }

                default:
                    print("⚠️ Unknown verification step: \(currentStep)")
                    await MainActor.run {
                        self.state = .error("Unknown verification step")
                        self.showError("Unknown verification step")
                    }
                    return
                }

            } catch {
                print("❌ Failed to start verification: \(error.localizedDescription)")
                await MainActor.run {
                    self.state = .error("Failed to start verification. Please try again.")
                    self.showError("Failed to start verification. Please try again.")
                }
            }
        }
    }

    /// Map collected onboarding data to the backend's pre-screening contract.
    /// Submits pre-screening; if the backend says T&C must be accepted first,
    /// accepts them and retries once. Returns `true` when the caller should
    /// abort (citizenship blocked, or terms-acceptance failed) — in which case
    /// the user-facing error has already been surfaced.
    private func submitPreScreening(_ preScreening: KYCPreScreeningRequest, acceptTermsIfNeeded: Bool) async -> Bool {
        do {
            print("🔐 Submitting KYC pre-screening...")
            let status = try await edgeFunctionsService.kycPreScreening(preScreening)
            print("✅ Pre-screening state: \(status.state)")
            return false
        } catch let EdgeFunctionError.httpError(statusCode, body) where statusCode == 422 && body.contains("CITIZENSHIP_BLOCKED") {
            await MainActor.run {
                self.state = .idle
                self.showError("We are unable to service investors from your country at this time.")
            }
            return true
        } catch let EdgeFunctionError.httpError(statusCode, body)
                    where statusCode == 409 && body.contains("KYC.TERMS_ACCEPTANCE_REQUIRED") && acceptTermsIfNeeded {
            print("ℹ️ Pre-screening 409: backend requires T&C acceptance; accepting and retrying")
            do {
                _ = try await edgeFunctionsService.acceptTerms()
            } catch {
                await MainActor.run {
                    self.state = .idle
                    self.showError("Could not record Terms & Conditions acceptance: \(error.localizedDescription)")
                }
                return true
            }
            return await submitPreScreening(preScreening, acceptTermsIfNeeded: false)
        } catch let EdgeFunctionError.httpError(statusCode, _) where statusCode == 409 {
            print("ℹ️ Pre-screening rejected (409) — state advanced between snapshot and submission, continuing to SDK session")
            return false
        } catch {
            print("❌ Pre-screening failed: \(error.localizedDescription)")
            await MainActor.run {
                self.state = .idle
                self.showError("Pre-screening failed. Please try again.")
            }
            return true
        }
    }

    private func buildPreScreeningRequest() -> KYCPreScreeningRequest {
        let primary = countryCode(from: userData.citizenships.first ?? userData.citizenship) ?? ""
        let dual: String? = {
            guard userData.citizenships.count > 1 else { return nil }
            let second = userData.citizenships[1]
            return second.isEmpty ? nil : countryCode(from: second)
        }()
        let trimmedTin = userData.taxIdentificationNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDetails = userData.wealthSourceDetails.trimmingCharacters(in: .whitespacesAndNewlines)
        let fundsTitles = userData.wealthSources.isEmpty && !userData.wealthSource.isEmpty
            ? [userData.wealthSource]
            : userData.wealthSources
        return KYCPreScreeningRequest(
            primaryCitizenship: primary,
            dualCitizenship: dual,
            employmentStatus: backendEmploymentStatus(from: userData.employmentStatus),
            employerName: userData.employerName,
            employerAddress: userData.employerAddress,
            fundsSources: fundsTitles.map { backendFundsSource(from: $0) },
            fundsSourceDetails: trimmedDetails,
            taxIdentificationNumber: trimmedTin.isEmpty ? nil : trimmedTin
        )
    }

    /// Map UI employment status title to backend enum (`co.arvo.domain.kyc.model.EmploymentStatus`).
    private func backendEmploymentStatus(from uiTitle: String) -> String {
        switch uiTitle {
        case "Employed": return "SALARIED"
        case "Self-employed", "Self Employed": return "SELF_EMPLOYED"
        case "Unemployed": return "UNEMPLOYED"
        case "Retired": return "RETIRED"
        case "Student": return "STUDENT"
        default: return "SALARIED"
        }
    }

    /// Map UI wealth source title to backend enum (`co.arvo.domain.kyc.model.FundsSource`).
    /// Looks up the current dropdown option list so titles and backend values stay in sync.
    private func backendFundsSource(from uiTitle: String) -> String {
        if let match = DropdownOption.wealthSourceOptions.first(where: { $0.title == uiTitle }) {
            return match.value
        }
        return "OTHER"
    }

    /// Resolve a country name (e.g. "Poland") to ISO code (e.g. "PL").
    /// Falls back to the input if it's already a 2-letter code.
    private func countryCode(from countryName: String) -> String? {
        guard !countryName.isEmpty else { return nil }
        if countryName.count == 2 { return countryName.uppercased() }
        let locale = Locale(identifier: "en_US")
        for code in Locale.Region.isoRegions.map(\.identifier) {
            if locale.localizedString(forRegionCode: code)?.localizedCaseInsensitiveCompare(countryName) == .orderedSame {
                return code
            }
        }
        return nil
    }
    
    // MARK: - Sumsub Mobile SDK

    /// Hand the short-lived backend-minted access token to the Sumsub Mobile
    /// SDK and present it modally on top of the onboarding overlay. On
    /// dismissal we poll `POST /api/v1/kyc/status` with backoff — the SDK's
    /// own state callback is *not* authoritative; only the backend snapshot is.
    private func launchSumsubMobileSDK(accessToken: String) {
        state = .idle
        SumsubLauncher.launch(
            accessToken: accessToken,
            refreshAccessToken: { [weak self] in
                // Token-expiration: re-call backend to mint a fresh token.
                // Returning nil aborts the SDK session.
                guard let self else { return nil }
                do {
                    let refreshed = try await self.edgeFunctionsService.postKycStatus()
                    return refreshed.sdk?.accessToken
                } catch {
                    print("⚠️ Sumsub token refresh failed: \(error.localizedDescription)")
                    return nil
                }
            },
            onDidDismiss: { [weak self] outcome in
                Task { @MainActor in self?.handleSumsubDidDismiss(outcome: outcome) }
            }
        )
    }

    /// Poll `POST /api/v1/kyc/status` with backoff to absorb the Sumsub →
    /// backend webhook latency and route to the right UI surface. Skipped
    /// entirely when the SDK reports the user dismissed before submitting —
    /// in that case the applicant exists in Sumsub but no documents were
    /// uploaded, so an "in progress" UI would be misleading.
    private func handleSumsubDidDismiss(outcome: SumsubLauncher.DismissOutcome) {
        VerificationBannerManager.shared.recordSumsubDismiss(outcome)
        if outcome == .didNotSubmit {
            print("🔄 Sumsub SDK dismissed without submission — staying on verifyIdentity step")
            state = .idle
            return
        }
        print("🔄 Sumsub SDK dismissed (\(outcome)) — polling /api/v1/kyc/status with backoff")
        state = .loading

        Task {
            let maxAttempts = 6
            let pollIntervalNs: UInt64 = 2_500_000_000
            var lastStatus: KYCStatusV1Response?

            for attempt in 1...maxAttempts {
                do {
                    let status = try await edgeFunctionsService.postKycStatus()
                    lastStatus = status
                    print("📡 KYC poll \(attempt)/\(maxAttempts): \(status.state)")

                    let typed = status.applicantStatus
                    let isTerminal = typed == .approved
                        || typed == .pendingEdd
                        || typed == .kycRejected
                        || typed == .eddRejected
                        || typed == .preScreeningFailed
                        || typed == .frozen
                        || typed == .reVerificationRequired
                        || typed == .additionalVerificationRequired
                    if isTerminal { break }
                } catch {
                    print("⚠️ KYC poll \(attempt)/\(maxAttempts) failed: \(error)")
                }

                if attempt < maxAttempts {
                    try? await Task.sleep(nanoseconds: pollIntervalNs)
                }
            }

            await MainActor.run {
                guard let status = lastStatus else {
                    print("❌ All KYC status polls failed — staying on verifyIdentity step")
                    self.state = .idle
                    return
                }

                switch status.applicantStatus {
                case .approved, .pendingEdd:
                    print("✅ Verification complete (\(status.state)) — dismissing onboarding")
                    self.userData.isIdentityVerified = true
                    self.state = .success
                    OnboardingManager.shared.dismissOnboarding()
                    // Dispatch directly with the polled status so the "Verification
                    // complete" popup fires immediately — `checkVerificationStatus`
                    // would be early-returned by `suppressedUntilNextLaunch` if the
                    // user had ever tapped Do This Later, deferring the popup to
                    // the following app launch.
                    VerificationBannerManager.shared.dispatchUI(for: status)
                case .kycInProgress, .actionRequired, .notStarted, .draft, .termsAccepted, .preScreeningRequired,
                     .eddRequired, .none:
                    print("ℹ️ Status still \(status.state) after polling — surfacing in-progress UI")
                    self.state = .idle
                    VerificationBannerManager.shared.dispatchUI(for: status)
                case .kycRejected, .preScreeningFailed, .eddRejected, .frozen,
                     .reVerificationRequired, .additionalVerificationRequired:
                    print("⚠️ Verification ended with \(status.state) — surfacing rejection UI")
                    self.state = .idle
                    OnboardingManager.shared.dismissOnboarding()
                    VerificationBannerManager.shared.dispatchUI(for: status)
                }
            }
        }
    }

    private func handleEnterManually() {
        // Handle manual entry for address
        moveToNextStep()
    }

    /// Reset onboarding back to the first step (e.g. when user denies T&C)
    func resetToFirstStep() {
        print("🔄 OnboardingViewModel - resetToFirstStep called")
        dismissKeyboard()
        errorMessage = nil
        state = .idle

        // Reset to default unified flow configuration
        configuration = OnboardingConfiguration(flowType: .unified)
        currentStepIndex = 0

        // Clear user data
        userData = OnboardingUserData()
    }

    func moveToNextStep() {
        print("🔄 OnboardingViewModel - moveToNextStep called")
        print("   - Current step index: \(currentStepIndex)")
        print("   - Current step: \(currentStep)")
        print("   - Is last step: \(isLastStep)")
        print("   - Total steps: \(configuration.steps.count)")

        guard !isLastStep else {
            print("   - Cannot move to next step: already at last step")
            return
        }

        // Dismiss keyboard when transitioning between steps
        dismissKeyboard()

        // Save profile data for the step we're leaving (before moving to next step)
        // Capture the current step before it changes
        let stepToSave = currentStep

        // Clear any error message when moving to next step
        errorMessage = nil

        // Save profile data at key steps (async, but don't block navigation)
        Task {
            await saveProfileDataForStep(stepToSave)
        }

        // Update step index with animation first (keep loading state during transition)
        var transaction = SwiftUI.Transaction(animation: .easeInOut(duration: 0.3))
        transaction.disablesAnimations = false
        withTransaction(transaction) {
            currentStepIndex += 1

            // Auto-skip employer address for statuses that have no employer
            if currentStepIndex < configuration.steps.count,
               configuration.steps[currentStepIndex] == .employerAddress {
                let status = userData.employmentStatus
                if status == "Retired" || status == "Student" || status == "Unemployed" {
                    print("   ⏭ Skipping employerAddress (status: \(status))")
                    currentStepIndex += 1
                }
            }
        }

        // Reset state to idle after transition completes
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
            guard let self = self else { return }
            self.state = .idle
        }

        // Save progress after moving to next step
        saveOnboardingProgress()

        print("   - Moved to step index: \(currentStepIndex)")
        print("   - New step: \(currentStep)")

        // Auto-advance if configured
        if configuration.autoAdvanceOnCompletion && currentStep == .loading {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self.moveToNextStep()
            }
        }
    }

    /// Save profile data at specific onboarding steps using KYC endpoints
    private func saveProfileDataAtCurrentStep() async {
        await saveProfileDataForStep(currentStep)
    }

    /// Save profile data for a specific step using KYC endpoints
    private func saveProfileDataForStep(_ step: OnboardingStep) async {
        switch step {
        case .investmentAmount:
            print("💾 Saving investment data via KYC first step")
            await saveInvestmentAmount()

        case .employmentStatus:
            print("💾 Saving employment status via KYC second step")
            await saveEmploymentStatus()

        case .workDetails:
            print("💾 Saving employment industry and job title via KYC third step")
            await saveEmploymentIndustryAndJobTitle()

        case .employmentDetails:
            print("💾 Saving employer details via KYC fourth step")
            await saveEmployerDetails()

        case .employerAddress:
            print("💾 Saving employer address via KYC fifth step")
            await saveEmployerAddress()

        case .wealthSource:
            print("💾 Saving wealth source via KYC sixth step")
            await saveWealthSource()

        default:
            // Don't save for other steps
            break
        }
    }

    /// Save investment amount (KYC first step)
    private func saveInvestmentAmount() async {
        guard let amount = parseInvestmentAmount(from: userData.monthlyInvestmentAmount) else {
            print("⚠️ No valid investment amount to save")
            return
        }

        do {
            let amountDouble = Double(truncating: amount as NSDecimalNumber)
            _ = try await edgeFunctionsService.setKYCFirstStep(amountDouble)
            print("✅ Investment amount saved: \(amountDouble)")
        } catch {
            print("❌ Failed to save investment amount: \(error.localizedDescription)")
        }
    }

    /// Save employment status (KYC second step)
    private func saveEmploymentStatus() async {
        guard !userData.employmentStatus.isEmpty else {
            print("⚠️ No employment status to save")
            return
        }

        do {
            guard let employmentStatusId = await findDictionaryValueId(by: userData.employmentStatus, in: "employment_status") else {
                print("⚠️ Could not find employment status ID for: \(userData.employmentStatus)")
                return
            }

            _ = try await edgeFunctionsService.setKYCSecondStep(employmentStatusId)
            print("✅ Employment status saved: \(userData.employmentStatus)")
        } catch {
            print("❌ Failed to save employment status: \(error.localizedDescription)")
        }
    }

    /// Save employment industry and job title (KYC third step)
    private func saveEmploymentIndustryAndJobTitle() async {
        guard !userData.employmentIndustry.isEmpty, !userData.jobTitle.isEmpty else {
            print("⚠️ Missing employment industry or job title")
            return
        }

        do {
            guard let industryId = await findDictionaryValueId(by: userData.employmentIndustry, in: "employment_industry"),
                  let jobTitleId = await findDictionaryValueId(by: userData.jobTitle, in: "job_title") else {
                print("⚠️ Could not find industry or job title IDs")
                return
            }

            _ = try await edgeFunctionsService.setKYCThirdStep(
                employmentIndustryId: industryId,
                jobTitleId: jobTitleId
            )
            print("✅ Employment industry and job title saved")
        } catch {
            print("❌ Failed to save employment industry and job title: \(error.localizedDescription)")
        }
    }

    /// Save employer details (KYC fourth step)
    private func saveEmployerDetails() async {
        guard !userData.employerName.isEmpty else {
            print("⚠️ No employer name to save")
            return
        }

        do {
            guard let countryId = await findDictionaryValueId(by: userData.countryOfEmployment, in: "country_of_employment") else {
                print("⚠️ Could not find country of employment ID")
                return
            }

            _ = try await edgeFunctionsService.setKYCFourthStep(
                name: userData.employerName,
                countryOfEmploymentId: countryId,
                fullAddress: userData.employerAddress
            )
            print("✅ Employer details saved")
        } catch {
            print("❌ Failed to save employer details: \(error.localizedDescription)")
        }
    }

    /// Save employer address (KYC fifth step)
    private func saveEmployerAddress() async {
        // Extract address components from userData.employerAddress
        // For now, we'll use the full address as street and leave other fields empty
        // This can be enhanced later to parse the address properly

        do {
            guard let countryId = await findDictionaryValueId(by: userData.countryOfEmployment, in: "country_of_employment") else {
                print("⚠️ Could not find country of employment ID")
                return
            }

            // Parse address - for now, use full address as street
            let street = userData.employerAddress
            let apartment = "" // Can be extracted from address if available
            let city = "" // Can be extracted from address
            let postalCode = "" // Can be extracted from address

            _ = try await edgeFunctionsService.setKYCFifthStep(
                street: street,
                apartment: apartment,
                city: city,
                postalCode: postalCode,
                countryOfEmploymentId: countryId
            )
            print("✅ Employer address saved")
        } catch {
            print("❌ Failed to save employer address: \(error.localizedDescription)")
        }
    }

    /// Save wealth source (KYC sixth step)
    private func saveWealthSource() async {
        guard !userData.wealthSource.isEmpty else {
            print("⚠️ No wealth source to save")
            return
        }

        do {
            guard let wealthSourceId = await findDictionaryValueId(by: userData.wealthSource, in: "wealth_source") else {
                print("⚠️ Could not find wealth source ID")
                return
            }

            _ = try await edgeFunctionsService.setKYCSixthStep(wealthSourceId)
            print("✅ Wealth source saved: \(userData.wealthSource)")
        } catch {
            print("❌ Failed to save wealth source: \(error.localizedDescription)")
        }
    }

    private func completeOnboarding() {
        state = .loading

        // Only verify KYC if we're in a verification flow (where all KYC steps are required)
        // For sign-up/login flows, KYC steps are optional and may not be completed
        Task {
            if configuration.flowType == .verification {
                do {
                    // Call final verification endpoint to ensure all steps are complete
                    _ = try await edgeFunctionsService.verifyKYC()
                    print("✅ KYC verification completed")
                } catch {
                    print("⚠️ KYC verification check failed: \(error.localizedDescription)")
                    // Continue with onboarding completion even if verification check fails
                }
            } else {
                print("ℹ️ Skipping KYC verification for \(configuration.flowType) flow")
            }

            // Simulate completion process
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.state = .success
                // Handle onboarding completion
                self.handleOnboardingComplete()
            }
        }
    }

    private func handleOnboardingComplete() {
        clearOnboardingProgress()

        if configuration.flowType == .verification {
            OnboardingManager.shared.dismissOnboarding()
            return
        }
        OnboardingManager.shared.completeOnboarding()
    }

    private func showError(_ message: String) {
        errorMessage = message
        state = .error(message)

        // Clear error after 3 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            self.errorMessage = nil
            self.state = .idle
        }
    }

    private func isPasswordValid() -> Bool {
        let password = userData.password
        // Minimum 8 characters required
        guard password.count >= 8 else {
            return false
        }
        let level = calculatePasswordStrengthLevel(password)
        return level >= 2 // Medium (2) or Strong (3)
    }

    private func calculatePasswordStrengthLevel(_ password: String) -> Int {
        var score = 0

        // Length ≥ 8: Basic minimum (+1 point)
        if password.count >= 8 {
            score += 1
        }

        // Length ≥ 12: Bonus for longer passwords (+1 point)
        if password.count >= 12 {
            score += 1
        }

        // Contains uppercase letter (A-Z) (+1 point)
        if password.rangeOfCharacter(from: .uppercaseLetters) != nil {
            score += 1
        }

        // Contains lowercase letter (a-z) (+1 point)
        if password.rangeOfCharacter(from: .lowercaseLetters) != nil {
            score += 1
        }

        // Contains number (0-9) (+1 point)
        if password.rangeOfCharacter(from: .decimalDigits) != nil {
            score += 1
        }

        // Contains symbol (!@#$%^&* etc.) (+1 point)
        let hasSpecialChars = password.rangeOfCharacter(from: CharacterSet(charactersIn: "!@#$%^&*()_+-=[]{}|;:,.<>?")) != nil
        if hasSpecialChars {
            score += 1
        }

        // Score 0-2: Weak (1)
        // Score 3-4: Medium (2)
        // Score 5-6: Strong (3)
        if score <= 2 {
            return 1
        } else if score <= 4 {
            return 2
        } else {
            return 3
        }
    }

    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: email)
    }

    private func handleRequestResetLink() {
        guard validateCurrentStep() else {
            showError("Please enter a valid email address")
            return
        }

        state = .loading

        // Simulate API call to send reset link
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.state = .success
            self.moveToNextStep()
        }
    }

    private func handleBackToLogin() {
        // Switch back to sign-in flow
        configuration = OnboardingConfiguration(flowType: .unified)
        currentStepIndex = 0
        errorMessage = nil
        state = .idle
    }

    private func handleSubmitPassword() {
        guard validateCurrentStep() else {
            showError("Please ensure passwords match and meet requirements")
            return
        }

        state = .loading

        // Simulate API call to update password
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.state = .success
            // Complete the flow and return to sign-in
            self.handleBackToLogin()
        }
    }

    private func handleCancelPassword() {
        // Return to sign-in flow
        handleBackToLogin()
    }

    // MARK: - Authentication Methods

    private func handleSignIn() {
        state = .loading

        Task {
            do {
                let response = try await authService.signIn(
                    email: userData.email,
                    password: userData.password
                )

                print("✅ Sign in successful: \(response.user.email ?? "No email")")

                await MainActor.run {
                    self.state = .success
                    self.moveToNextStep()
                }
            } catch {
                let errorMessage = authService.extractErrorMessage(from: error)
                await MainActor.run {
                    self.state = .error(errorMessage)
                    self.showError(errorMessage)
                }
            }
        }
    }

    private func handleSignUp() {
        print("🔄 OnboardingViewModel - handleSignUp called")
        print("   - Current step: \(currentStep)")
        print("   - Current step index: \(currentStepIndex)")
        
        Task { @MainActor in
            self.state = .loading
        }

        Task {
            // First, try to sign in to check if account already exists
            do {
                let signInResponse = try await authService.signIn(
                    email: userData.email,
                    password: userData.password
                )

                print("✅ Sign in successful: \(signInResponse.user.email ?? "No email")")
                print("   - User ID: \(signInResponse.user.id)")
                print("   - Email confirmed at: \(signInResponse.user.emailConfirmedAt?.description ?? "nil")")
                print("   - User is already authenticated, no email confirmation needed")

                // User is already authenticated, complete onboarding
                await MainActor.run {
                    self.state = .success
                    print("✅ User is authenticated, completing onboarding")
                    OnboardingManager.shared.completeOnboarding()
                }

            } catch {
                // Sign in failed, try to sign up
                print("📝 Sign in failed, attempting sign up: \(error.localizedDescription)")

                do {
                    let signUpResponse = try await authService.signUp(
                        email: userData.email,
                        password: userData.password
                    )

                    print("✅ Sign up successful: \(signUpResponse.user.email ?? "No email")")
                    print("   - User ID: \(signUpResponse.user.id)")
                    print("   - Email confirmed at: \(signUpResponse.user.emailConfirmedAt?.description ?? "nil")")
                    print("   - Created at: \(signUpResponse.user.createdAt.description)")

                    // Move directly to next step (state is already .loading, will be reset after transition)
                    // For sign-up, always check if email confirmation is needed
                    if signUpResponse.user.emailConfirmedAt == nil {
                        print("📧 Email confirmation required, moving to confirm code step")
                        print("   - Current step before move: \(self.currentStep)")
                    } else {
                        print("✅ Email already confirmed, proceeding to next step")
                        print("   - Current step before move: \(self.currentStep)")
                    }

                    // Call moveToNextStep on main actor to ensure UI updates
                    await MainActor.run {
                        self.moveToNextStep()
                    }

                } catch {
                    let errorMessage = authService.extractErrorMessage(from: error)
                    await MainActor.run {
                        self.state = .error(errorMessage)
                        self.showError(errorMessage)
                    }
                }
            }
        }
    }

    private func handleConfirmCode() {
        print("🔐 OnboardingViewModel - handleConfirmCode called")
        print("   - Current step index: \(currentStepIndex)")
        print("   - Verification code: \(userData.verificationCode)")
        print("   - Flow type: \(configuration.flowType)")
        state = .loading

        // For unified flow, use passwordless OTP verification
        if configuration.flowType == .unified {
            handleUnifiedConfirmCode()
            return
        }

        // Legacy flow handling
        Task {
            do {
                let response = try await authService.verifyOTP(
                    email: userData.email,
                    token: userData.verificationCode,
                    type: .email
                )

                print("✅ OTP verification successful: \(response.user.email ?? "No email")")

                await MainActor.run {
                    self.state = .success
                    print("🔐 Moving to next step after successful verification")
                    self.moveToNextStep()
                }
            } catch {
                print("❌ OTP verification failed: \(error.localizedDescription)")
                let errorMessage = authService.extractErrorMessage(from: error)
                state = .error(errorMessage)
                showError(errorMessage)
            }
        }
    }

    // MARK: - Unified Flow Methods

    /// Handle email entry step - send OTP to email
    private func handleEmailEntry() {
        print("📧 OnboardingViewModel - handleEmailEntry called")
        print("   - Email: \(userData.email)")
        state = .loading

        Task {
            do {
                // Send OTP to email using passwordless auth
                try await authService.sendOTP(email: userData.email)
                print("✅ OTP sent successfully to: \(userData.email)")

                await MainActor.run {
                    self.state = .success
                    // Start resend countdown timer
                    self.startResendTimer()
                    // Move to confirm code step
                    self.moveToNextStep()
                }
            } catch {
                print("❌ Failed to send OTP: \(error.localizedDescription)")
                let errorMessage = authService.extractErrorMessage(from: error)
                await MainActor.run {
                    self.state = .error(errorMessage)
                    self.showError(errorMessage)
                }
            }
        }
    }

    /// Handle confirm code step for unified flow - verify OTP and detect new vs existing user
    private func handleUnifiedConfirmCode() {
        print("🔐 OnboardingViewModel - handleUnifiedConfirmCode called")

        Task {
            do {
                // Verify OTP using passwordless auth
                let response = try await authService.verifyPasswordlessOTP(
                    email: userData.email,
                    token: userData.verificationCode
                )

                print("✅ Passwordless OTP verification successful: \(response.user.email ?? "No email")")

                // Check if user profile exists to determine if new or existing user
                do {
                    let profileCheck = try await edgeFunctionsService.checkProfileInitData()
                    let profileComplete = profileCheck.isProfileComplete
                    print("📋 OnboardingViewModel - Profile check result: isComplete=\(profileComplete)")

                    await MainActor.run {
                        self.isNewUser = !profileComplete
                        self.state = .success
                        // Stop resend timer
                        self.stopResendTimer()

                        if profileComplete {
                            // Existing user with complete profile - complete onboarding
                            print("✅ Existing user detected, completing onboarding")
                            self.completeOnboarding()
                        } else {
                            // New user or incomplete profile - show T&C
                            print("🆕 New user detected, updating steps for new user flow")

                            // Update configuration with new user steps
                            let newUserSteps = OnboardingConfiguration.unifiedNewUserSteps()
                            self.configuration = OnboardingConfiguration(
                                flowType: .unified,
                                steps: newUserSteps,
                                allowBackNavigation: self.configuration.allowBackNavigation,
                                allowSkipSteps: self.configuration.allowSkipSteps,
                                autoAdvanceOnCompletion: self.configuration.autoAdvanceOnCompletion
                            )

                            // Jump to T&C step (legally required, must be accepted before continuing)
                            if let tcIndex = self.configuration.steps.firstIndex(of: .termsAndConditions) {
                                print("🔄 Jumping to T&C at index \(tcIndex)")
                                self.currentStepIndex = tcIndex
                            } else {
                                self.moveToNextStep()
                            }
                        }
                    }
                } catch {
                    // If profile check fails, assume new user
                    print("⚠️ Profile check failed, assuming new user: \(error.localizedDescription)")
                    await MainActor.run {
                        self.isNewUser = true
                        self.state = .success
                        self.stopResendTimer()

                        // Update configuration with new user steps
                        let newUserSteps = OnboardingConfiguration.unifiedNewUserSteps()
                        self.configuration = OnboardingConfiguration(
                            flowType: .unified,
                            steps: newUserSteps,
                            allowBackNavigation: self.configuration.allowBackNavigation,
                            allowSkipSteps: self.configuration.allowSkipSteps,
                            autoAdvanceOnCompletion: self.configuration.autoAdvanceOnCompletion
                        )

                        // Jump to T&C step (legally required, must be accepted before continuing)
                        if let tcIndex = self.configuration.steps.firstIndex(of: .termsAndConditions) {
                            print("🔄 Jumping to T&C at index \(tcIndex)")
                            self.currentStepIndex = tcIndex
                        } else {
                            self.moveToNextStep()
                        }
                    }
                }
            } catch {
                print("❌ Passwordless OTP verification failed: \(error.localizedDescription)")
                let errorMessage = authService.extractErrorMessage(from: error)
                await MainActor.run {
                    self.state = .error(errorMessage)
                    self.showError(errorMessage)
                }
            }
        }
    }

    // MARK: - Resend Timer Methods

    /// Start the 60-second resend countdown timer
    private func startResendTimer() {
        resendCountdown = 60
        resendTimer?.invalidate()
        resendTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self = self else { return }
                if self.resendCountdown > 0 {
                    self.resendCountdown -= 1
                } else {
                    self.stopResendTimer()
                }
            }
        }
    }

    /// Stop the resend timer
    private func stopResendTimer() {
        resendTimer?.invalidate()
        resendTimer = nil
    }

    /// Resend OTP code (for unified flow)
    public func resendOTP() {
        guard resendCountdown == 0 else {
            print("⏳ Resend timer still active: \(resendCountdown)s remaining")
            return
        }

        print("📧 OnboardingViewModel - resendOTP called")
        state = .loading

        Task {
            do {
                try await authService.sendOTP(email: userData.email)
                print("✅ OTP resent successfully to: \(userData.email)")

                await MainActor.run {
                    self.state = .idle
                    self.startResendTimer()
                    self.showError("Verification code sent successfully")
                }
            } catch {
                print("❌ Failed to resend OTP: \(error.localizedDescription)")
                let errorMessage = authService.extractErrorMessage(from: error)
                await MainActor.run {
                    self.state = .error(errorMessage)
                    self.showError(errorMessage)
                }
            }
        }
    }

    // MARK: - Keyboard Dismissal
    
    /// Dismiss the keyboard by resigning first responder
    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

// MARK: - Social Provider
private enum SocialProvider {
    case google
    case apple
}

// MARK: - Import for notifications
@preconcurrency import UserNotifications

