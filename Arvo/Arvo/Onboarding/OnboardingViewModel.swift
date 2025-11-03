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

@MainActor
public class OnboardingViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published public var configuration: OnboardingConfiguration
    @Published public var userData: OnboardingUserData
    @Published public var state: OnboardingState = .idle
    @Published public var currentStepIndex: Int = 0
    @Published public var errorMessage: String?
    @Published public var isRestoringProgress: Bool = false
    
    // MARK: - Persistence Keys
    private let onboardingProgressKey = "onboarding_progress_step_index"
    private let onboardingUserDataKey = "onboarding_user_data"
    
    // MARK: - Private Properties
    private var cancellables = Set<AnyCancellable>()
    private let authService = AuthService.shared
    private let googleSignInHelper = GoogleSignInHelper.shared
    private let databaseService = DatabaseService.shared
    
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
        let savedStepIndex = UserDefaults.standard.integer(forKey: onboardingProgressKey)
        
        // Only restore if we have a valid saved step and user is authenticated
        if savedStepIndex > 0 && authService.isAuthenticated {
            print("🔄 Restoring onboarding progress: step \(savedStepIndex)")
            isRestoringProgress = true
            currentStepIndex = savedStepIndex
            
            // Restore user data
            if let userDataData = UserDefaults.standard.data(forKey: onboardingUserDataKey),
               let restoredUserData = try? JSONDecoder().decode(OnboardingUserData.self, from: userDataData) {
                userData = restoredUserData
                print("✅ Restored user data from previous session")
            }
            
            // Reset the flag after view updates to allow view to update without animation
            DispatchQueue.main.async {
                self.isRestoringProgress = false
            }
        }
    }
    
    /// Clear onboarding progress (called when onboarding is completed)
    private func clearOnboardingProgress() {
        print("🗑️ Clearing onboarding progress")
        UserDefaults.standard.removeObject(forKey: onboardingProgressKey)
        UserDefaults.standard.removeObject(forKey: onboardingUserDataKey)
    }
    
    /// Save profile data to backend
    private func saveProfileData() async {
        guard let userId = authService.currentUser?.id else {
            print("❌ No authenticated user found for profile creation")
            return
        }
        
        print("💾 Saving profile data for user: \(userId)")
        
        do {
            // Create profile from onboarding data
            let profile = Profile(
                id: userId,
                createdAt: Date(),
                updatedAt: Date(),
                kycState: .unverified,
                userId: userId,
                firstName: userData.firstName.isEmpty ? nil : userData.firstName,
                lastName: userData.lastName.isEmpty ? nil : userData.lastName,
                phonePrefix: userData.phoneNumber.isEmpty ? nil : extractPhonePrefix(from: userData.phoneNumber),
                phoneNumber: userData.phoneNumber.isEmpty ? nil : extractPhoneNumber(from: userData.phoneNumber),
                residency: await findCountryUUID(by: userData.residency),
                birthdate: userData.dateOfBirth.isEmpty ? nil : userData.dateOfBirth,
                kycStatus: .unverified,
                citizenship: await findCountryUUID(by: userData.citizenship),
                investPerMonth: parseInvestmentAmount(from: userData.monthlyInvestmentAmount),
                employmentStatus: await findDictionaryValueUUID(by: userData.employmentStatus, in: "employment_status"),
                employmentIndustry: await findDictionaryValueUUID(by: userData.employmentIndustry, in: "employment_industry"),
                jobTitle: await findDictionaryValueUUID(by: userData.jobTitle, in: "job_title"),
                wealthSource: await findDictionaryValueUUID(by: userData.wealthSource, in: "wealth_source")
            )
            
            let savedProfile = try await databaseService.upsertProfile(profile)
            print("✅ Profile saved successfully: \(savedProfile.id)")
            
            // Set display name in auth object if we have name data
            await updateAuthDisplayName()
            
        } catch {
            print("❌ Failed to save profile: \(error.localizedDescription)")
            // Don't throw error here to avoid breaking onboarding flow
            // Profile can be updated later
        }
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
    
    /// Parse date from string
    private func parseDate(from dateString: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter.date(from: dateString)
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
    
    /// Find country UUID by country code (countries are stored as dictionary values)
    private func findCountryUUID(by countryCode: String) async -> UUID? {
        guard !countryCode.isEmpty else { return nil }
        
        do {
            // Countries are stored as dictionary values, not in a separate countries table
            return try await databaseService.findDictionaryValueUUID(by: countryCode, in: "countries")
        } catch {
            print("❌ Failed to find country UUID for '\(countryCode)': \(error.localizedDescription)")
            return nil
        }
    }
    
    /// Find dictionary value UUID by value and dictionary type
    private func findDictionaryValueUUID(by value: String, in dictionaryType: String) async -> UUID? {
        guard !value.isEmpty else { return nil }
        
        do {
            return try await databaseService.findDictionaryValueUUID(by: value, in: dictionaryType)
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
        
        // Try to restore progress, otherwise start from beginning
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
        }
    }
    
    public func updateUserData<T>(_ keyPath: WritableKeyPath<OnboardingUserData, T>, value: T) {
        userData[keyPath: keyPath] = value
    }
    
    public func validateCurrentStep() -> Bool {
        switch currentStep {
        case .welcome:
            return true // Welcome step doesn't require validation
        case .signIn:
            return !userData.email.isEmpty && !userData.password.isEmpty
        case .signUp:
            return !userData.email.isEmpty && !userData.password.isEmpty && isPasswordValid()
        case .confirmCode:
            return userData.verificationCode.count == 6
        case .createAccount:
            return !userData.firstName.isEmpty && 
                   !userData.lastName.isEmpty && 
                   !userData.email.isEmpty &&
                   !userData.phoneNumber.isEmpty &&
                   !userData.dateOfBirth.isEmpty &&
                   !userData.citizenship.isEmpty &&
                   !userData.residency.isEmpty
        case .employmentStatus:
            return !userData.employmentStatus.isEmpty
        case .employmentDetails:
            return !userData.employerName.isEmpty && 
                   !userData.countryOfEmployment.isEmpty &&
                   !userData.employerAddress.isEmpty
        case .employerAddress:
            return !userData.employerAddress.isEmpty
        case .workDetails:
            return !userData.employmentIndustry.isEmpty && !userData.jobTitle.isEmpty
        case .wealthSource:
            return !userData.wealthSource.isEmpty
        case .investmentAmount:
            return !userData.monthlyInvestmentAmount.isEmpty
        case .verifyAccount, .verifyIdentity:
            return true // These are optional steps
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
            showError("Please fill in all required fields")
            return
        }
        
        // Handle authentication for sign-in and sign-up steps
        if currentStep == .signIn {
            print("   - Handling sign in")
            handleSignIn()
        } else if currentStep == .signUp {
            print("   - Handling sign up")
            handleSignUp()
        } else if currentStep == .confirmCode {
            print("   - Handling confirm code")
            handleConfirmCode()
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
        
        withAnimation(.easeInOut(duration: 0.3)) {
            currentStepIndex = max(0, currentStepIndex - 1)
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
        state = .loading
        
        Task {
            do {
                let response: Session
                switch provider {
                case .google:
                    response = try await googleSignInHelper.signIn()
                    print("✅ Google sign in successful: \(response.user.email ?? "No email")")
                case .apple:
                    response = try await authService.signInWithApple()
                    print("✅ Apple sign in successful: \(response.user.email ?? "No email")")
                }
                
                state = .success
                // Move to next step or complete onboarding based on flow
                if configuration.flowType == .logIn {
                    completeOnboarding()
                } else {
                    moveToNextStep()
                }
            } catch {
                let errorMessage = authService.extractErrorMessage(from: error)
                state = .error(errorMessage)
                showError(errorMessage)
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
        moveToNextStep()
    }
    
    private func handleStartVerification() {
        state = .loading
        
        // Simulate verification process
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            switch self.currentStep {
            case .verifyAccount:
                self.userData.isAddressVerified = true
            case .verifyIdentity:
                self.userData.isIdentityVerified = true
            default:
                break
            }
            self.state = .success
            self.moveToNextStep()
        }
    }
    
    private func handleEnterManually() {
        // Handle manual entry for address
        moveToNextStep()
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

        // Save profile data at key steps
        Task {
            await saveProfileDataAtCurrentStep()
        }

        // Clear any error message when moving to next step
        errorMessage = nil
        
        // Update step index with animation first (keep loading state during transition)
        var transaction = SwiftUI.Transaction(animation: .easeInOut(duration: 0.3))
        transaction.disablesAnimations = false
        withTransaction(transaction) {
            currentStepIndex += 1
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
    
    /// Save profile data at specific onboarding steps
    private func saveProfileDataAtCurrentStep() async {
        switch currentStep {
        case .createAccount:
            print("💾 Saving basic profile data after createAccount step")
            await saveProfileData()
            
        case .employmentDetails:
            print("💾 Saving employment data after employmentDetails step")
            await saveProfileData()
            
        case .investmentAmount:
            print("💾 Saving investment data after investmentAmount step")
            await saveProfileData()
            
        case .verifyIdentity:
            print("💾 Saving verification data after verifyIdentity step")
            await saveProfileData()
            
        case .verified:
            print("💾 Final profile save after verification complete")
            await saveProfileData()
            
        default:
            // Don't save for other steps
            break
        }
    }
    
    private func completeOnboarding() {
        state = .loading
        
        // Save final profile data before completing onboarding
        Task {
            await saveProfileData()
            
            // Simulate completion process
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self.state = .success
                // Handle onboarding completion
                self.handleOnboardingComplete()
            }
        }
    }
    
    private func handleOnboardingComplete() {
        // Clear saved progress since onboarding is complete
        clearOnboardingProgress()
        
        // If this is verification flow, just dismiss and check banner status
        if configuration.flowType == .verification {
            OnboardingManager.shared.dismissOnboarding()
            
            // Re-check verification status after completion
            Task {
                await VerificationBannerManager.shared.checkVerificationStatus()
            }
        } else {
            // Complete onboarding and dismiss the view
            OnboardingManager.shared.completeOnboarding()
        }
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
        configuration = OnboardingConfiguration(flowType: .logIn)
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
                state = .success
                // For sign-in flow, complete onboarding after successful authentication
                if configuration.flowType == .logIn {
                    completeOnboarding()
                } else {
                    moveToNextStep()
                }
            } catch {
                let errorMessage = authService.extractErrorMessage(from: error)
                state = .error(errorMessage)
                showError(errorMessage)
            }
        }
    }
    
    private func handleSignUp() {
        print("🔄 OnboardingViewModel - handleSignUp called")
        print("   - Current step: \(currentStep)")
        print("   - Current step index: \(currentStepIndex)")
        state = .loading
        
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
                state = .success
                
                // User is already authenticated, change flow to login and complete onboarding
                print("✅ User is authenticated, changing flow to login and completing onboarding")
                OnboardingManager.shared.startOnboarding(flow: .logIn)
                OnboardingManager.shared.completeOnboarding()
                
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
                    state = .error(errorMessage)
                    showError(errorMessage)
                }
            }
        }
    }
    
    private func handleConfirmCode() {
        print("🔐 OnboardingViewModel - handleConfirmCode called")
        print("   - Current step index: \(currentStepIndex)")
        print("   - Verification code: \(userData.verificationCode)")
        state = .loading
        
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
    
    // MARK: - Flow Switching Methods
    public func switchToSignUpFlow() {
        // Switch to sign-up flow
        configuration = OnboardingConfiguration(flowType: .signUp)
        currentStepIndex = 0
        errorMessage = nil
        state = .idle
    }
    
    public func switchToSignInFlow() {
        // Switch to sign-in flow
        configuration = OnboardingConfiguration(flowType: .logIn)
        currentStepIndex = 0
        errorMessage = nil
        state = .idle
    }
}

// MARK: - Social Provider
private enum SocialProvider {
    case google
    case apple
}

// MARK: - Import for notifications
import UserNotifications
