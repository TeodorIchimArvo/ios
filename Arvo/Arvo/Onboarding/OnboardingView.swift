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
                // Progress indicator (optional) - hide on sign-in and sign-up first screens
                if viewModel.configuration.steps.count > 1 && 
                   !((viewModel.currentStep == .signIn || viewModel.currentStep == .signUp) && viewModel.currentStepIndex == 0) {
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
        .contentShape(Rectangle())
        .onTapGesture {
            // Dismiss keyboard when tapping on background
            dismissKeyboard()
        }
        .onAppear {
            viewModel.startOnboarding()
            // Lock orientation to portrait
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                windowScene.requestGeometryUpdate(.iOS(interfaceOrientations: .portrait))
            }
        }
    }
    
    // MARK: - Background View
    private var backgroundView: some View {
        ZStack {
            // For sign-up/sign-in flows, show blurred logged-in state background
            if viewModel.configuration.flowType == .signUp || viewModel.configuration.flowType == .logIn {
                // Show a blurred version of the background to simulate logged-in state
                if let backgroundImageName = viewModel.currentStep.backgroundImage {
                    Image(designSystem: backgroundImageName)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .ignoresSafeArea(.all)
                        .blur(radius: 30)
                } else {
                    // Use a map-like gradient background that mimics the PropertiesView
                    ZStack {
                        // Base gradient
                        LinearGradient(
                            colors: [
                                Color(hex: "#E8F5E8"),
                                Color(hex: "#F4F4F1"),
                                Color(hex: "#E8F5E8")
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        
                        // Add some texture/noise to simulate map
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.1),
                                        Color.clear,
                                        Color.white.opacity(0.05)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                    }
                    .ignoresSafeArea(.all)
                    .blur(radius: 15)
                }
            } else {
                // Background image for other flows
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
            }
            
            // Overlay for better text readability
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea(.all)
        }
    }
    
    // MARK: - Helper Functions
    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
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
            KeyboardAwareCard(
                maxHeight: geometry.size.height * 0.85 - 100,
                step: step,
                viewModel: viewModel,
                isAnimating: isAnimating,
                header: { stepHeader(for: step) },
                content: { stepContent(for: step) },
                actions: { stepActions(for: step) }
            )
        }
    }
    
    // MARK: - Keyboard Aware Card
    private struct KeyboardAwareCard<Header: View, Content: View, Actions: View>: View {
        let maxHeight: CGFloat
        let step: OnboardingStep
        @ObservedObject var viewModel: OnboardingViewModel
        let isAnimating: Bool
        let header: () -> Header
        let content: () -> Content
        let actions: () -> Actions
        @State private var keyboardHeight: CGFloat = 0
        @State private var focusedFieldFrame: CGRect? = nil
        @State private var cardFrame: CGRect = .zero
        
        var body: some View {
            VStack(spacing: 0) {
                // Top bar with icon/step counter and close button
                let shouldUseCenterAlignment = step == .welcome || step == .signIn || step == .signUp || step == .confirmCode
                
                HStack(alignment: .top) {
                    // Icon and step counter (left-aligned for non-center steps)
                    if !shouldUseCenterAlignment {
                        VStack(alignment: .leading, spacing: 8) {
                            Image.arvoLogo
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 40, height: 40)
                            
                            // Step counter (for all flows with multiple steps)
                            if viewModel.configuration.steps.count > 1 {
                                Text("STEP \(viewModel.currentStepIndex + 1) / \(viewModel.configuration.steps.count)")
                                    .font(.blinkerSemiBold(size: 12))
                                    .foregroundColor(.gray)
                                    .tracking(0.5)
                            }
                        }
                        .padding(.top, 16)
                        .padding(.leading, 20)
                    }
                    
                    Spacer()
                    
                // Close button (for verification flow)
                if viewModel.configuration.flowType == .verification {
                        Button(action: {
                            viewModel.handleAction(.close)
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.blinker(size: 24))
                                .foregroundColor(.gray)
                        }
                        .padding(.top, 16)
                        .padding(.trailing, 20)
                    }
                }
                
                // Header (tappable to dismiss keyboard)
                header()
                    .padding(.top, viewModel.configuration.flowType == .verification ? 8 : (shouldUseCenterAlignment ? 20 : 8))
                    .padding(.horizontal, 20)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        dismissKeyboard()
                    }
                    .allowsHitTesting(true)
                
                // Content and actions with conditional scrolling
                ConditionalScrollView(
                    maxHeight: maxHeight,
                    keyboardHeight: keyboardHeight,
                    focusedFieldFrame: focusedFieldFrame,
                    cardFrame: cardFrame,
                    content: {
                        VStack(spacing: 0) {
                            // Content
                            content()
                                .padding(.horizontal, 20)
                                .padding(.top, 16)
                                .background(
                                    GeometryReader { geometry in
                                        Color.clear
                                            .preference(key: FocusedFieldPreferenceKey.self, value: geometry.frame(in: .named("cardContent")))
                                    }
                                )
                            
                            // Actions
                            actions()
                                .padding(.horizontal, 20)
                                .padding(.top, 20)
                                .padding(.bottom, 20)
                        }
                        .coordinateSpace(name: "cardContent")
                    }
                )
            }
            .frame(maxWidth: .infinity)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.1), radius: 20, x: 0, y: 10)
            .scaleEffect(isAnimating ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isAnimating)
            .background(
                GeometryReader { geometry in
                    Color.clear
                        .preference(key: CardFramePreferenceKey.self, value: geometry.frame(in: .global))
                }
            )
            .offset(y: keyboardHeight > 0 ? -min(keyboardHeight * 0.5, 150) : 0)
            .animation(.easeOut(duration: 0.25), value: keyboardHeight)
            .onTapGesture {
                // Dismiss keyboard when tapping on card background (non-interactive areas)
                dismissKeyboard()
            }
            .onPreferenceChange(CardFramePreferenceKey.self) { frame in
                cardFrame = frame
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { notification in
                if let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
                    keyboardHeight = keyboardFrame.height
                    // Use a small delay to let the keyboard animation start, then find focused field
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        if let firstResponder = UIResponder.currentFirstResponder as? UITextField {
                            if let window = firstResponder.window {
                                let textFieldFrame = firstResponder.convert(firstResponder.bounds, to: window)
                                focusedFieldFrame = textFieldFrame
                            }
                        }
                    }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                keyboardHeight = 0
                focusedFieldFrame = nil
            }
        }
        
        // Helper function to dismiss keyboard
        private func dismissKeyboard() {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
    
    // MARK: - Preference Keys
    private struct CardFramePreferenceKey: PreferenceKey {
        static var defaultValue: CGRect = .zero
        static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
            value = nextValue()
        }
    }
    
    private struct FocusedFieldPreferenceKey: PreferenceKey {
        static var defaultValue: CGRect? = nil
        static func reduce(value: inout CGRect?, nextValue: () -> CGRect?) {
            if value == nil {
                value = nextValue()
            }
        }
    }
    
    // MARK: - Helper Methods
    
    // MARK: - Conditional Scroll View
    private struct ConditionalScrollView<Content: View>: View {
        let maxHeight: CGFloat
        let keyboardHeight: CGFloat
        let focusedFieldFrame: CGRect?
        let cardFrame: CGRect
        let content: () -> Content
        @State private var contentHeight: CGFloat = 0
        @State private var scrollViewContentFrame: CGRect = .zero
        
        // Calculate dynamic padding based on focused field position
        private var dynamicPadding: CGFloat {
            guard keyboardHeight > 0,
                  let fieldFrame = focusedFieldFrame,
                  cardFrame.height > 0,
                  cardFrame.minY > 0 else {
                // Default padding when no field is focused or card frame not available
                return keyboardHeight > 0 ? max(keyboardHeight * 0.3, 50) : 0
            }
            
            // Calculate field position relative to screen
            let screenHeight = UIScreen.main.bounds.height
            let keyboardTop = screenHeight - keyboardHeight
            let fieldBottom = fieldFrame.maxY
            let fieldTop = fieldFrame.minY
            
            // Calculate card's visible area (accounting for card offset)
            let cardOffset = keyboardHeight > 0 ? -min(keyboardHeight * 0.5, 150) : 0
            let cardTop = cardFrame.minY + cardOffset
            let cardBottom = cardFrame.maxY + cardOffset
            
            // Check if field would be covered by keyboard
            let margin: CGFloat = 20 // Margin above keyboard
            let desiredFieldBottom = keyboardTop - margin
            
            // If field is below the desired position (would be covered by keyboard)
            if fieldBottom > desiredFieldBottom {
                // Calculate how much we need to scroll to show the field
                let fieldHeight: CGFloat = 50 // Approximate text field height
                let paddingNeeded = fieldBottom - desiredFieldBottom + fieldHeight + margin
                return max(paddingNeeded, 50) // Minimum 50pt padding
            }
            
            // Field is already visible, but add some padding for comfort
            return max(keyboardHeight * 0.2, 30)
        }
        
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
                                            scrollViewContentFrame = geometry.frame(in: .global)
                                        }
                                        .onChange(of: geometry.size.height) { _, newHeight in
                                            contentHeight = newHeight
                                        }
                                        .onChange(of: geometry.frame(in: .global)) { _, newFrame in
                                            scrollViewContentFrame = newFrame
                                        }
                                }
                            )
                            .padding(.bottom, dynamicPadding)
                    }
                    .frame(maxHeight: maxHeight)
                    .scrollDismissesKeyboard(.interactively)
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
            // Logo centered (only for center-aligned steps)
            let shouldUseCenterAlignment = step == .welcome || step == .signIn || step == .signUp || step == .confirmCode
            
            if shouldUseCenterAlignment {
            Image.arvoLogo
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 40, height: 40)
            
                // Step counter (for verification flow with center alignment)
            if viewModel.configuration.flowType == .verification && viewModel.configuration.steps.count > 1 {
                Text("STEP \(viewModel.currentStepIndex + 1) / \(viewModel.configuration.steps.count)")
                        .font(.blinkerSemiBold(size: 12))
                    .foregroundColor(.gray)
                    .tracking(0.5)
                }
            }
            
            // Determine alignment: center for welcome, signIn, signUp, and confirmCode; leading for all others
            let textAlignment: TextAlignment = shouldUseCenterAlignment ? .center : .leading
            
            // Title (only if not empty)
            if !step.title.isEmpty {
                Text(step.title)
                    .font(.blinkerBold(size: 24))
                    .foregroundColor(.black)
                    .multilineTextAlignment(textAlignment)
                    .frame(maxWidth: .infinity, alignment: shouldUseCenterAlignment ? .center : .leading)
            }
            
            // Subtitle (only if not empty)
            if !step.subtitle.isEmpty {
                Text(step.subtitle)
                    .font(.blinker(size: 16))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(textAlignment)
                    .lineLimit(nil)
                    .frame(maxWidth: .infinity, alignment: shouldUseCenterAlignment ? .center : .leading)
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
        let isLoading = viewModel.state == .loading && step == .createAccount
        let isValid = viewModel.validateCurrentStep()
        
        if isLoading {
            // Show loading button with spinner for createAccount step
            Button(action: {}) {
                HStack(spacing: 8) {
                    Spacer()
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                    Text(title)
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.primaryOrange.opacity(0.5))
                .cornerRadius(8)
            }
            .disabled(true)
            .frame(maxWidth: .infinity)
        } else {
            PrimaryButton(
                title: title,
                style: .primary,
                state: (viewModel.state == .loading || !isValid) ? .disabled : .normal,
                widthMode: .fullWidth,
                action: {
                    guard isValid else { return }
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
            .opacity(isValid ? 1.0 : 0.8)
        }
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
                        .font(.blinker(size: 14))
                        .foregroundColor(.gray)
                    
                    Button("Sign Up") {
                        viewModel.switchToSignUpFlow()
                    }
                    .font(.blinkerSemiBold(size: 14))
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
                        .font(.blinker(size: 14))
                        .foregroundColor(.gray)
                    
                    Button("Sign In") {
                        viewModel.switchToSignInFlow()
                    }
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundColor(.black)
                }
                .padding(.horizontal, 20)
            }
        case .confirmCode:
            HStack {
                Button("< Back to Login") {
                    viewModel.handleAction(.back)
                }
                .font(.blinkerSemiBold(size: 14))
                .foregroundColor(.gray)
                
                Spacer()
                
                Button("Resend Code") {
                    viewModel.handleAction(.resendCode)
                }
                .font(.blinkerSemiBold(size: 14))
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
        case .investmentAmount:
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
                        .font(.blinkerSemiBold(size: 14))
                    Text("Back to Login")
                        .font(.blinkerSemiBold(size: 16))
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
                        .font(.blinkerSemiBold(size: 16))
                }
                .foregroundStyle(.gray)
            }
        case .createPassword:
            Button(action: {
                viewModel.handleAction(.cancelPassword)
            }) {
                Text("Cancel")
                    .font(.blinkerSemiBold(size: 16))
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
                    .font(.blinkerSemiBold(size: 14))
                    .foregroundColor(.gray)
                    .padding(.horizontal, 16)
                
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 1)
            }
            .padding(.horizontal, 20)
            
            // Google Sign-in
            PrimaryButton(
                title: viewModel.configuration.flowType == .signUp ? "Sign Up with Google" : "Sign in with Google",
                style: .secondary,
                iconName: "google",
                widthMode: .fullWidth,
                action: {
                    viewModel.handleAction(.signInWithGoogle)
                }
            )
            
            // Apple Sign-in
            PrimaryButton(
                title: viewModel.configuration.flowType == .signUp ? "Sign Up with Apple" : "Sign in with Apple",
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
                    .font(.blinkerSemiBold(size: 14))

                Text("Back")
                    .font(.blinkerSemiBold(size: 14))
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
