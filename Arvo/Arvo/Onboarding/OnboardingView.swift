//
//  OnboardingView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

public struct OnboardingView: View {
    @StateObject private var viewModel: OnboardingViewModel
    @State private var isAnimating: Bool = false
    
    public init(configuration: OnboardingConfiguration) {
        self._viewModel = StateObject(wrappedValue: OnboardingViewModel(configuration: configuration))
    }
    
    public var body: some View {
        ZStack {
            // Main content
            VStack(spacing: 0) {
                // Progress indicator (optional)
                if viewModel.configuration.steps.count > 1 {
                    progressIndicator
                        .padding(.top, 20)
                        .padding(.horizontal, 20)
                }
                
                // Step content
                stepContentView
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .padding(.horizontal, 20)
        .background(backgroundView)
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .onAppear {
            viewModel.startOnboarding()
        }
    }
    
    // MARK: - Background View
    private var backgroundView: some View {
        ZStack {
            // Background image
            if let backgroundImage = viewModel.currentStep.backgroundImage {
                Image(designSystem: backgroundImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .ignoresSafeArea(.all)
            } else {
                // Fallback background
                Rectangle()
                    .fill(Color.filterLightGray)
                    .ignoresSafeArea(.all)
            }
            
            // Overlay for better text readability
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea(.all)
        }
    }
    
    // MARK: - Progress Indicator
    private var progressIndicator: some View {
        HStack(spacing: 8) {
                ForEach(0..<viewModel.configuration.steps.count, id: \.self) { index in
                Circle()
                    .fill(index <= viewModel.currentStepIndex ? Color.primaryOrange : Color.filterBorderGray)
                    .frame(width: 8, height: 8)
                    .scaleEffect(index == viewModel.currentStepIndex ? 1.2 : 1.0)
                    .animation(viewModel.isRestoringProgress ? nil : .easeInOut(duration: 0.3), value: viewModel.currentStepIndex)
            }
        }
    }
    
    // MARK: - Step Content View
    private var stepContentView: some View {
        GeometryReader { geometry in
            HStack(spacing: 0) {
                ForEach(Array(viewModel.configuration.steps.enumerated()), id: \.offset) { index, step in
                    stepView(for: step, at: index)
                        .frame(width: geometry.size.width)
                        .offset(x: CGFloat(index - viewModel.currentStepIndex) * geometry.size.width)
                }
            }
            .offset(x: -CGFloat(viewModel.currentStepIndex) * geometry.size.width)
            .animation(viewModel.isRestoringProgress ? nil : .easeInOut(duration: 0.4), value: viewModel.currentStepIndex)
        }
        .clipped()
    }
    
    // MARK: - Individual Step View
    private func stepView(for step: OnboardingStep, at index: Int) -> some View {
        GeometryReader { geometry in
            VStack {
                Spacer()
                stepCard(for: step, geometry: geometry)
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    // MARK: - Step Card
    @ViewBuilder
    private func stepCard(for step: OnboardingStep, geometry: GeometryProxy) -> some View {
        if step == .loading {
            // Loading step - card with just content, no header or actions
            VStack(spacing: 0) {
                // Content only
                stepContent(for: step)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 32)
            }
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: 10)
        } else {
            // Regular step - full card with header and content
            VStack(spacing: 0) {
                // Close button (for verification flow)
                if viewModel.configuration.flowType == .verification {
                    HStack {
                        Spacer()
                        Button(action: {
                            viewModel.handleAction(.close)
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(.top, 16)
                    .padding(.trailing, 20)
                }
                
                // Header
                stepHeader(for: step)
                    .padding(.top, viewModel.configuration.flowType == .verification ? 8 : 20)
                    .padding(.horizontal, 20)
                
                // Content and actions with conditional scrolling
                ConditionalScrollView(
                    maxHeight: geometry.size.height * 0.85 - 100,
                    content: {
                        VStack(spacing: 0) {
                            // Content
                            stepContent(for: step)
                                .padding(.horizontal, 20)
                                .padding(.top, 16)
                            
                            // Actions
                            stepActions(for: step)
                                .padding(.horizontal, 20)
                                .padding(.top, 20)
                                .padding(.bottom, 20)
                        }
                    }
                )
            }
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: 10)
            .scaleEffect(isAnimating ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isAnimating)
        }
    }
    
    // MARK: - Helper Methods
    
    // MARK: - Conditional Scroll View
    private struct ConditionalScrollView<Content: View>: View {
        let maxHeight: CGFloat
        let content: () -> Content
        @State private var contentHeight: CGFloat = 0
        
        var body: some View {
            Group {
                if contentHeight > maxHeight {
                    // Content exceeds max height - use ScrollView
                    ScrollView {
                        content()
                            .background(
                                GeometryReader { geometry in
                                    Color.clear
                                        .onAppear {
                                            contentHeight = geometry.size.height
                                        }
                                        .onChange(of: geometry.size.height) { _, newHeight in
                                            contentHeight = newHeight
                                        }
                                }
                            )
                    }
                    .frame(maxHeight: maxHeight)
                } else {
                    // Content fits - no ScrollView needed
                    content()
                        .background(
                            GeometryReader { geometry in
                                Color.clear
                                    .onAppear {
                                        contentHeight = geometry.size.height
                                    }
                                    .onChange(of: geometry.size.height) { _, newHeight in
                                        contentHeight = newHeight
                                    }
                            }
                        )
                }
            }
        }
    }
    
    // MARK: - Step Header
    @ViewBuilder
    private func stepHeader(for step: OnboardingStep) -> some View {
        VStack(spacing: 16) {
            // Logo centered
            Image.arvoLogo
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 40, height: 40)
            
            // Step counter (for verification flow)
            if viewModel.configuration.flowType == .verification && viewModel.configuration.steps.count > 1 {
                Text("STEP \(viewModel.currentStepIndex + 1) / \(viewModel.configuration.steps.count)")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.gray)
                    .tracking(0.5)
            }
            
            // Title (only if not empty)
            if !step.title.isEmpty {
                Text(step.title)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
            }
            
            // Subtitle (only if not empty)
            if !step.subtitle.isEmpty {
                Text(step.subtitle)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
            }
        }
    }
    
    // MARK: - Step Content
    @ViewBuilder
    private func stepContent(for step: OnboardingStep) -> some View {
        switch step {
        case .welcome:
            WelcomeStepView(viewModel: viewModel)
        case .signIn:
            SignInStepView(viewModel: viewModel)
        case .signUp:
            SignUpStepView(viewModel: viewModel)
        case .confirmCode:
            ConfirmCodeStepView(viewModel: viewModel)
        case .createAccount:
            CreateAccountStepView(viewModel: viewModel)
        case .employmentStatus:
            EmploymentStatusStepView(viewModel: viewModel)
        case .employmentDetails:
            EmploymentDetailsStepView(viewModel: viewModel)
        case .employerAddress:
            EmployerAddressStepView(viewModel: viewModel)
        case .workDetails:
            WorkDetailsStepView(viewModel: viewModel)
        case .wealthSource:
            WealthSourceStepView(viewModel: viewModel)
        case .investmentAmount:
            InvestmentAmountStepView(viewModel: viewModel)
        case .verifyAccount:
            VerifyAccountStepView(viewModel: viewModel)
        case .verifyIdentity:
            VerifyIdentityStepView(viewModel: viewModel)
        case .notifications:
            NotificationsStepView(viewModel: viewModel)
        case .loading:
            LoadingStepView(viewModel: viewModel)
        case .verified:
            VerifiedStepView(viewModel: viewModel)
        case .forgotPassword:
            ForgotPasswordStepView(viewModel: viewModel)
        case .resetLinkSent:
            ResetLinkSentStepView(viewModel: viewModel)
        case .createPassword:
            CreatePasswordStepView(viewModel: viewModel)
        case .termsAndConditions:
            TermsAndConditionsStepView(viewModel: viewModel)
        case .residentialSituation:
            ResidentialSituationStepView(viewModel: viewModel)
        case .finalCheck:
            FinalCheckStepView(viewModel: viewModel)
        }
    }
    
    // MARK: - Step Actions
    private func stepActions(for step: OnboardingStep) -> some View {
        VStack(spacing: 12) {
            // Primary action
            if step != .resetLinkSent {
                primaryActionButton(for: step)
            }

            // Secondary action
            secondaryAction(for: step)

            // Back navigation
            if viewModel.configuration.allowBackNavigation && viewModel.currentStepIndex > 0 {
                backButton
            }
        }
    }
    
    // MARK: - Primary Action Button
    @ViewBuilder
    private func primaryActionButton(for step: OnboardingStep) -> some View {
        let (title, action) = primaryActionInfo(for: step)
        
        PrimaryButton(
            title: title,
            style: .primary,
            state: viewModel.state == .loading ? .disabled : .normal,
            widthMode: .fullWidth,
            action: {
                withAnimation {
                    isAnimating = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation {
                        isAnimating = false
                    }
                    action()
                }
            }
        )
    }
    
    // MARK: - Secondary Action
    @ViewBuilder
    private func secondaryAction(for step: OnboardingStep) -> some View {
        switch step {
        case .signIn:
            VStack(spacing: 16) {
                // Social sign-in buttons
                socialSignInButtons
                
                // No account yet? Sign Up link
                HStack {
                    Text("No account yet?")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.gray)
                    
                    Button("Sign Up") {
                        viewModel.switchToSignUpFlow()
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.black)
                }
                .padding(.horizontal, 20)
            }
        case .signUp:
            VStack(spacing: 16) {
                // Social sign-in buttons
                socialSignInButtons
                
                // Already have account? Sign In link
                HStack {
                    Text("Already have an account?")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.gray)
                    
                    Button("Sign In") {
                        viewModel.switchToSignInFlow()
                    }
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.black)
                }
                .padding(.horizontal, 20)
            }
        case .confirmCode:
            HStack {
                Button("< Back to Login") {
                    viewModel.handleAction(.back)
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.gray)
                
                Spacer()
                
                Button("Resend Code") {
                    viewModel.handleAction(.resendCode)
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.gray)
            }
            .padding(.horizontal, 20)
        case .notifications:
            PrimaryButton(
                title: "Do this later",
                style: .secondary,
                widthMode: .fullWidth,
                action: {
                    viewModel.handleAction(.doThisLater)
                }
            )
        case .verifyIdentity:
            PrimaryButton(
                title: "Do this later",
                style: .secondary,
                widthMode: .fullWidth,
                action: {
                    viewModel.handleAction(.doThisLater)
                }
            )
        case .verifyAccount:
            PrimaryButton(
                title: "Do this later",
                style: .secondary,
                widthMode: .fullWidth,
                action: {
                    viewModel.handleAction(.doThisLater)
                }
            )
        case .residentialSituation:
            PrimaryButton(
                title: "Do this later",
                style: .secondary,
                widthMode: .fullWidth,
                action: {
                    viewModel.handleAction(.doThisLater)
                }
            )
        case .forgotPassword:
            Button(action: {
                viewModel.handleAction(.backToLogin)
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 14, weight: .medium))
                    Text("Back to Login")
                        .font(.system(size: 16, weight: .medium))
                }
                .foregroundStyle(.gray)
            }
        case .resetLinkSent:
            Button(action: {
                viewModel.moveToNextStep()//handleAction(.backToLogin)
            }) {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                    Text("Back to Login")
                        .font(.system(size: 16, weight: .medium))
                }
                .foregroundStyle(.gray)
            }
        case .createPassword:
            Button(action: {
                viewModel.handleAction(.cancelPassword)
            }) {
                Text("Cancel")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.gray)
            }
        default:
            EmptyView()
        }
    }
    
    // MARK: - Social Sign-in Buttons
    private var socialSignInButtons: some View {
        VStack(spacing: 12) {
            // Separator
            HStack {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 1)
                
                Text("or")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
                    .padding(.horizontal, 16)
                
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 1)
            }
            .padding(.horizontal, 20)
            
            // Google Sign-in
            PrimaryButton(
                title: "Sign in with Google",
                style: .secondary,
                iconName: "google",
                widthMode: .fullWidth,
                action: {
                    viewModel.handleAction(.signInWithGoogle)
                }
            )
            
            // Apple Sign-in
            PrimaryButton(
                title: "Sign in with Apple",
                style: .secondary,
                iconName: "apple",
                widthMode: .fullWidth,
                action: {
                    viewModel.handleAction(.signInWithApple)
                }
            )
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Back Button
    private var backButton: some View {
        Button(action: {
            viewModel.handleAction(.back)
        }) {
            HStack(spacing: 4) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .medium))

                Text("Back")
                    .font(.system(size: 14, weight: .medium))
            }
            .padding(.top, 8)
            .foregroundStyle(Color.darkGray)
        }
    }
    
    // MARK: - Helper Methods
    private func primaryActionInfo(for step: OnboardingStep) -> (String, () -> Void) {
        switch step {
        case .welcome:
            return ("Sign In", { viewModel.handleAction(.next) })
        case .signIn:
            return ("Sign In", { viewModel.handleAction(.next) })
        case .signUp:
            return ("Continue", { viewModel.handleAction(.next) })
        case .confirmCode:
            return ("Confirm Code", { viewModel.handleAction(.next) })
        case .createAccount:
            return ("Continue", { viewModel.handleAction(.next) })
        case .employmentStatus, .employmentDetails, .employerAddress, .workDetails, .wealthSource:
            return ("Next step", { viewModel.handleAction(.next) })
        case .investmentAmount:
            return ("Next step", { viewModel.handleAction(.next) })
        case .verifyAccount:
            return ("Upload Photos", { viewModel.handleAction(.startVerification) })
        case .verifyIdentity:
            return ("Start Verification", { viewModel.handleAction(.startVerification) })
        case .notifications:
            return ("Allow Notifications", { viewModel.handleAction(.allowNotifications) })
        case .loading:
            return ("Loading...", {})
        case .verified:
            return ("Start Building Your Wealth", { viewModel.handleAction(.next) })
        case .forgotPassword:
            return ("Request reset link", { viewModel.handleAction(.requestResetLink) })
        case .resetLinkSent:
            return ("Back to Login", { viewModel.handleAction(.backToLogin) })
        case .createPassword:
            return ("Submit", { viewModel.handleAction(.submitPassword) })
        case .termsAndConditions:
            return ("Accept", { viewModel.handleAction(.next) })
        case .residentialSituation:
            return ("Next step", { viewModel.handleAction(.next) })
        case .finalCheck:
            return ("Confirm", { viewModel.handleAction(.next) })
        }
    }
}

// MARK: - Preview
struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView(configuration: OnboardingConfiguration(flowType: .signUp))
    }
}
