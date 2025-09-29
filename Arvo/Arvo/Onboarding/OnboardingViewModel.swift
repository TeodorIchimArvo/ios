//
//  OnboardingViewModel.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import Foundation
import SwiftUI
import Combine

@MainActor
public class OnboardingViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published public var configuration: OnboardingConfiguration
    @Published public var userData: OnboardingUserData
    @Published public var state: OnboardingState = .idle
    @Published public var currentStepIndex: Int = 0
    @Published public var errorMessage: String?
    
    // MARK: - Private Properties
    private var cancellables = Set<AnyCancellable>()
    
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
    public func startOnboarding() {
        state = .idle
        currentStepIndex = 0
        errorMessage = nil
        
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
        }
    }
    
    // MARK: - Private Methods
    private func handleNext() {
        guard validateCurrentStep() else {
            showError("Please fill in all required fields")
            return
        }
        
        if isLastStep {
            completeOnboarding()
        } else {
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
        // Handle close action - this would typically dismiss the onboarding
        // and return to the main app or previous screen
        state = .idle
    }
    
    private func handleResendCode() {
        state = .loading
        
        // Simulate API call
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.state = .success
            self.showError("Verification code sent successfully")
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
        
        // Simulate social sign-in
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.state = .success
            self.moveToNextStep()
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
        guard !isLastStep else { return }
        
        // Clear any error message when moving to next step
        errorMessage = nil
        state = .idle
        
        withAnimation(.easeInOut(duration: 0.3)) {
            currentStepIndex += 1
        }
        
        // Auto-advance if configured
        if configuration.autoAdvanceOnCompletion && currentStep == .loading {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                self.moveToNextStep()
            }
        }
    }
    
    private func completeOnboarding() {
        state = .loading
        
        // Simulate completion process
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.state = .success
            // Handle onboarding completion
            self.handleOnboardingComplete()
        }
    }
    
    private func handleOnboardingComplete() {
        // Complete onboarding and dismiss the view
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
        return password.count >= 8 && 
               password.rangeOfCharacter(from: .letters) != nil &&
               password.rangeOfCharacter(from: .decimalDigits) != nil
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
