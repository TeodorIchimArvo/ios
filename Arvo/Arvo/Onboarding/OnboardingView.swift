//
//  OnboardingView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem
import Networking

public struct OnboardingView: View {
    @StateObject private var viewModel: OnboardingViewModel
    @State private var isAnimating: Bool = false
    @State private var showLogoutConfirmation: Bool = false
    
    public init(configuration: OnboardingConfiguration) {
        self._viewModel = StateObject(wrappedValue: OnboardingViewModel(configuration: configuration))
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            // Step content
            stepContentView
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .padding(.horizontal, viewModel.configuration.flowType == .verification ? 0 : 12)
        .background(backgroundView)
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .contentShape(Rectangle())
        .onTapGesture {
            // Dismiss keyboard when tapping on background
            dismissKeyboard()
        }
        .onAppear {
            // If the previous session left an in-flight verification Task
            // stalled on a slow `postKycStatus` await, state is still
            // `.loading` here and the primary button reads as greyed.
            // Drop the stale task so the button is immediately tappable.
            viewModel.cancelInFlightVerification()
            viewModel.startOnboarding()
            // Lock orientation to portrait
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                windowScene.requestGeometryUpdate(.iOS(interfaceOrientations: .portrait))
            }
        }
        .onDisappear {
            viewModel.cancelInFlightVerification()
        }
        .alert("Logout?", isPresented: $showLogoutConfirmation) {
            Button("Logout", role: .destructive) {
                Task { try? await AuthService.shared.signOut() }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Declining the Terms and Conditions will sign you out. Cancel to return to the Terms.")
        }
    }
    
    // MARK: - Background View
    private var backgroundView: some View {
        // Transparent background - the real app with blur is shown behind from AppRootView
        Color.clear
            .ignoresSafeArea(.all)
    }
    
    // MARK: - Helper Functions
    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
    
    // MARK: - Step Content View
    @ViewBuilder
    private var stepContentView: some View {
        if viewModel.configuration.flowType == .verification {
            // Verification flow: render only current step. The card stays put;
            // its inner content cross-fades/slides when the step changes.
            verificationStepContent
        } else {
            // Other flows: full horizontal slider with all steps.
            // .onboarding extends through the bottom safe area like KYC so the
            // sheet docks flush with the device edge.
            let isOnboarding = viewModel.configuration.flowType == .onboarding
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
            .ignoresSafeArea(edges: isOnboarding ? .bottom : [])
        }
    }

    // Verification flow: docked card at bottom, content swaps in place
    private var verificationStepContent: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                stepCard(for: viewModel.currentStep, geometry: geometry)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .ignoresSafeArea(edges: .bottom)
    }
    
    // MARK: - Individual Step View
    private func stepView(for step: OnboardingStep, at index: Int) -> some View {
        let flow = viewModel.configuration.flowType
        let isBottomSheet = flow == .verification || flow == .onboarding
        return GeometryReader { geometry in
            VStack(spacing: 0) {
                Spacer()
                stepCard(for: step, geometry: geometry)
                // Dock to bottom for verification + standalone .onboarding flow;
                // center for all other flows (sign-in / sign-up / unified / reset).
                if !isBottomSheet {
                    Spacer()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .ignoresSafeArea(edges: isBottomSheet ? .bottom : [])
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
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.12), radius: 18, x: 0, y: 4)
        } else {
            // Regular step - full card with header and content.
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
            let isVerification = viewModel.configuration.flowType == .verification
            let isOnboarding = viewModel.configuration.flowType == .onboarding
            let isBottomSheet = isVerification || isOnboarding
            VStack(spacing: 0) {
                // Top bar with icon/step counter and close button
                let shouldUseCenterAlignment = step == .welcome || step == .emailEntry || step == .signIn || step == .signUp || step == .confirmCode || step == .verified

                if isVerification {
                    // Verification top bar: logo on LEFT, [clock + stepper] stacked on RIGHT
                    let totalSteps = viewModel.configuration.steps.count
                    let remaining = max(1, totalSteps - viewModel.currentStepIndex)
                    HStack(alignment: .center) {
                        Image.arvoLogo
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 35, height: 36)

                        Spacer()

                        VStack(alignment: .trailing, spacing: 8) {
                            // Clock + time
                            HStack(spacing: 2) {
                                Image(systemName: "clock")
                                    .font(.system(size: 12))
                                Text("\(remaining) min")
                                    .font(.blinkerSemiBold(size: 14))
                            }
                            .foregroundColor(Color(red: 37/255, green: 35/255, blue: 34/255)) // #252322

                            // Stepper bars (all same width: 24x4, gap 8px)
                            HStack(spacing: 8) {
                                ForEach(0..<totalSteps, id: \.self) { index in
                                    RoundedRectangle(cornerRadius: 2)
                                        .fill(index <= viewModel.currentStepIndex
                                              ? Color.primaryOrange
                                              : Color(red: 214/255, green: 207/255, blue: 204/255)) // #d6cfcc
                                        .frame(width: 24, height: 4)
                                        .animation(viewModel.isRestoringProgress ? nil : .easeInOut(duration: 0.3), value: viewModel.currentStepIndex)
                                }
                            }
                        }
                    }
                    .padding(.top, 24)
                    .padding(.bottom, 16)
                    .padding(.horizontal, 16)
                } else {
                    HStack(alignment: .top) {
                        // Icon and step counter (left-aligned for non-center steps).
                        // The standalone .onboarding flow (T&C / referral / marketing /
                        // notifications) suppresses the logo + STEP counter to match
                        // Figma — its step views render their own per-step icon at the
                        // top of the body instead.
                        if !shouldUseCenterAlignment && !isOnboarding {
                            VStack(alignment: .leading, spacing: 8) {
                                Image.arvoLogo
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 35, height: 36)

                                if viewModel.configuration.steps.count > 1 {
                                    (Text("STEP \(viewModel.currentStepIndex + 1)")
                                        .font(.blinkerBold(size: 12))
                                        .foregroundColor(.textVeryDarkGray)
                                    + Text(" / \(viewModel.configuration.steps.count)")
                                        .font(.blinkerSemiBold(size: 12))
                                        .foregroundColor(.gray))
                                }
                            }
                            .padding(.top, 16)
                            .padding(.leading, 20)
                        }

                        Spacer()
                    }
                }
                
                // Body: header + content + actions.
                // For verification flow this group is keyed by step so it animates
                // smoothly when the user advances/back-navigates.
                Group {
                    VStack(spacing: 0) {
                        // Header (tappable to dismiss keyboard).
                        // .onboarding renders its own per-step icon at the top of
                        // the card (no logo bar above), so we add extra breathing
                        // room between the sheet's top edge and the icon.
                        header()
                            .padding(.top, isVerification ? 0 : (isOnboarding ? 32 : (shouldUseCenterAlignment ? 20 : 8)))
                            .padding(.horizontal, 16)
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
                                        .padding(.horizontal, 16)
                                        .padding(.top, isVerification ? 24 : 16)
                                        .background(
                                            GeometryReader { geometry in
                                                Color.clear
                                                    .preference(key: FocusedFieldPreferenceKey.self, value: geometry.frame(in: .named("cardContent")))
                                            }
                                        )

                                    // Actions
                                    actions()
                                        .padding(.horizontal, 16)
                                        .padding(.top, isVerification ? 24 : 20)
                                        .padding(.bottom, isVerification ? 12 : 20)
                                }
                                .coordinateSpace(name: "cardContent")
                            }
                        )
                    }
                }
                .id(isVerification ? "step-\(viewModel.currentStepIndex)" : "static")
                .transition(
                    isVerification
                    ? .asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                      )
                    : .identity
                )
                .animation(.easeInOut(duration: 0.35), value: viewModel.currentStepIndex)

                // Drag handle indicator at bottom for verification flow
                if isVerification {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(red: 136/255, green: 136/255, blue: 134/255)) // #888886
                        .frame(width: 64, height: 4)
                        .padding(.top, 6)
                        .padding(.bottom, 12)
                }
            }
            .frame(maxWidth: .infinity)
            .background(
                // Bottom-sheet flows extend the white background through the
                // bottom safe area so there's no visible gap between the card
                // and the screen edge.
                Color.white
                    .ignoresSafeArea(edges: isBottomSheet ? .bottom : [])
            )
            .clipShape(cardShape(isBottomSheet: isBottomSheet))
            .shadow(color: .black.opacity(0.12), radius: 18, x: 0, y: 4)
            .scaleEffect(isAnimating ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isAnimating)
            .background(
                GeometryReader { geometry in
                    Color.clear
                        .preference(key: CardFramePreferenceKey.self, value: geometry.frame(in: .global))
                }
            )
            .offset(y: keyboardOffset(isVerification: isVerification))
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

        private func cardShape(isBottomSheet: Bool) -> AnyShape {
            if isBottomSheet {
                return AnyShape(UnevenRoundedRectangle(
                    topLeadingRadius: 32,
                    bottomLeadingRadius: 0,
                    bottomTrailingRadius: 0,
                    topTrailingRadius: 32
                ))
            } else {
                return AnyShape(RoundedRectangle(cornerRadius: 20))
            }
        }

        private func keyboardOffset(isVerification: Bool) -> CGFloat {
            guard keyboardHeight > 0 else { return 0 }
            if isVerification {
                // Stick the card's bottom to the top of the keyboard. The bottom
                // ~60pt of the card (back button + drag handle area) gets covered
                // by the keyboard, leaving the field, primary button visible.
                let safeBottom = UIApplication.shared.connectedScenes
                    .compactMap { $0 as? UIWindowScene }
                    .first?
                    .windows
                    .first(where: { $0.isKeyWindow })?
                    .safeAreaInsets.bottom ?? 0
                let backButtonCover: CGFloat = 60
                return -max(0, keyboardHeight - safeBottom - backButtonCover)
            } else {
                // Other flows: keep the existing partial-shift behavior
                return -min(keyboardHeight * 0.5, 150)
            }
        }
    }
    
    // MARK: - Preference Keys
    private struct CardFramePreferenceKey: PreferenceKey {
        nonisolated(unsafe) static var defaultValue: CGRect = .zero
        static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
            value = nextValue()
        }
    }
    
    private struct FocusedFieldPreferenceKey: PreferenceKey {
        nonisolated(unsafe) static var defaultValue: CGRect? = nil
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
        let isVerification = viewModel.configuration.flowType == .verification
        let isOnboarding = viewModel.configuration.flowType == .onboarding
        VStack(alignment: .leading, spacing: isVerification ? 8 : 16) {
            // Per-step icon badge for the .onboarding flow (T&C / referral /
            // marketing / notifications) — sits above the title to match Figma.
            if isOnboarding {
                onboardingHeaderIcon(for: step)
            }

            // Logo centered (only for center-aligned steps)
            let shouldUseCenterAlignment = step == .welcome || step == .emailEntry || step == .signIn || step == .signUp || step == .confirmCode || step == .verified

            if shouldUseCenterAlignment {
            Image.arvoLogo
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 35, height: 36)
                .frame(maxWidth: .infinity, alignment: .center)
            
                // Step counter (for verification flow with center alignment)
            if viewModel.configuration.flowType == .verification && viewModel.configuration.steps.count > 1 {
                (Text("STEP \(viewModel.currentStepIndex + 1)")
                    .font(.blinkerBold(size: 12))
                    .foregroundColor(.textVeryDarkGray)
                + Text(" / \(viewModel.configuration.steps.count)")
                    .font(.blinkerSemiBold(size: 12))
                    .foregroundColor(.gray))
                }
            }
            
            // Determine alignment: center for welcome, signIn, signUp, and confirmCode; leading for all others
            let textAlignment: TextAlignment = shouldUseCenterAlignment ? .center : .leading
            
            // Title (only if not empty)
            if !step.title.isEmpty {
                Text(step.title)
                    .font(.blinkerBold(size: 30))
                    .tracking(-1)
                    .foregroundColor(KYCColors.sand2)
                    .multilineTextAlignment(textAlignment)
                    .frame(maxWidth: .infinity, alignment: shouldUseCenterAlignment ? .center : .leading)
            }

            // Subtitle (only if not empty)
            if !step.subtitle.isEmpty {
                Text(step.subtitle)
                    .font(isVerification ? .blinker(size: 16) : .blinker(size: 16))
                    .foregroundColor(isVerification ? Color(red: 106/255, green: 99/255, blue: 95/255) : .gray) // #6a635f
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
        case .emailEntry:
            EmailEntryStepView(viewModel: viewModel)
        case .signIn:
            SignInStepView(viewModel: viewModel)
        case .signUp:
            SignUpStepView(viewModel: viewModel)
        case .confirmCode:
            ConfirmCodeStepView(viewModel: viewModel)
        case .createAccount:
            CreateAccountStepView(viewModel: viewModel)
        case .phoneNumber:
            PhoneNumberStepView(viewModel: viewModel)
        case .citizenship:
            CitizenshipStepView(viewModel: viewModel)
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
        case .taxIdentificationNumber:
            TaxIdentificationStepView(viewModel: viewModel)
        case .verifyIdentity:
            VerifyIdentityStepView(viewModel: viewModel)
        case .referralCode:
            ReferralCodeStepView(viewModel: viewModel)
        case .marketingConsent:
            MarketingConsentStepView(viewModel: viewModel)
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
        let actionSpacing: CGFloat = step == .emailEntry ? 24 : 12
        return VStack(spacing: actionSpacing) {
            // Primary action
            if step != .resetLinkSent {
                primaryActionButton(for: step)
            }

            // Secondary action
            secondaryAction(for: step)

            // Back navigation — suppressed for .onboarding (Figma has no Back).
            if viewModel.configuration.allowBackNavigation
                && viewModel.currentStepIndex > 0
                && viewModel.configuration.flowType != .onboarding {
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
        let isVerification = viewModel.configuration.flowType == .verification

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
        } else if isVerification {
            // KYC primary button (44px height, 12px radius, 60% opacity when disabled)
            KYCPrimaryButton(
                title: title,
                isEnabled: viewModel.state != .loading && isValid
            ) {
                guard isValid else { return }
                action()
            }
        } else {
            PrimaryButton(
                title: title,
                style: .primary,
                state: (viewModel.state == .loading || !isValid) ? .disabled : .normal,
                borderMode: .medium,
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
        }
    }
    
    // MARK: - Secondary Action
    @ViewBuilder
    private func secondaryAction(for step: OnboardingStep) -> some View {
        switch step {
        case .emailEntry:
            // Social sign-in buttons for unified flow
            socialSignInButtons
        case .confirmCode:
            if viewModel.configuration.flowType == .unified {
                ConfirmCodeResendView(viewModel: viewModel)
            } else {
                EmptyView()
            }
        case .notifications:
            PrimaryButton(
                title: "Do this later",
                style: .secondary,
                widthMode: .fullWidth,
                action: {
                    viewModel.handleAction(.doThisLater)
                }
            )
        case .citizenship:
            KYCSecondaryButton(title: "Do This Later") {
                viewModel.handleAction(.doThisLater)
            }
        case .phoneNumber:
            KYCSecondaryButton(title: "Do This Later") {
                viewModel.handleAction(.doThisLater)
            }
        case .verifyIdentity:
            KYCSecondaryButton(title: "Do This Later") {
                viewModel.handleAction(.doThisLater)
            }
        case .taxIdentificationNumber:
            KYCSecondaryButton(title: "Skip For Now") {
                viewModel.skipTaxIdentificationNumber()
            }
        case .referralCode:
            if !viewModel.userData.referralCodeApplied {
                PrimaryButton(
                    title: "Skip",
                    style: .secondary,
                    widthMode: .fullWidth,
                    action: {
                        // Skip just advances — no validation, no redeem call.
                        viewModel.moveToNextStep()
                    }
                )
            } else {
                EmptyView()
            }
        case .notifications:
            PrimaryButton(
                title: "Not Now",
                style: .secondary,
                widthMode: .fullWidth,
                action: { viewModel.handleAction(.doThisLater) }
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
        case .termsAndConditions:
            PrimaryButton(
                title: "Deny",
                style: .secondary,
                widthMode: .fullWidth,
                action: { showLogoutConfirmation = true }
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
        let separatorColor = Color(red: 214/255, green: 207/255, blue: 204/255) // #D6CFCC
        let orColor = Color(red: 106/255, green: 99/255, blue: 95/255) // #6A635F
        return VStack(spacing: 24) {
            // Separator
            HStack(spacing: 8) {
                Rectangle()
                    .fill(separatorColor)
                    .frame(height: 1)

                Text("or")
                    .font(.blinker(size: 16))
                    .foregroundColor(orColor)

                Rectangle()
                    .fill(separatorColor)
                    .frame(height: 1)
            }

            VStack(spacing: 12) {
                // Google Sign-in
                PrimaryButton(
                    title: "Sign in with Google",
                    style: .secondary,
                    iconName: "google",
                    iconColored: true,
                    borderMode: .medium,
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
                    borderMode: .medium,
                    widthMode: .fullWidth,
                    action: {
                        viewModel.handleAction(.signInWithApple)
                    }
                )
            }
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
    
    // MARK: - Onboarding Header Icon

    @ViewBuilder
    private func onboardingHeaderIcon(for step: OnboardingStep) -> some View {
        switch step {
        case .termsAndConditions:
            iconBadge(systemName: "doc.text")
        case .referralCode:
            if viewModel.userData.referralCodeApplied {
                iconBadge(
                    systemName: "checkmark",
                    tint: KYCColors.successDark,
                    background: KYCColors.successLighter
                )
            } else {
                iconBadge(systemName: "person.2")
            }
        case .marketingConsent:
            iconBadge(systemName: "envelope", showNotificationDot: true)
        case .notifications:
            iconBadge(systemName: "bell", showNotificationDot: true)
        default:
            EmptyView()
        }
    }

    private func iconBadge(
        systemName: String,
        tint: Color = KYCColors.iconSoft,
        background: Color = KYCColors.bgWeak25,
        showNotificationDot: Bool = false
    ) -> some View {
        ZStack(alignment: .topTrailing) {
            ZStack {
                Circle()
                    .fill(background)
                    .frame(width: 40, height: 40)
                    .overlay(Circle().stroke(KYCColors.strokeSoft200, lineWidth: 1))
                Image(systemName: systemName)
                    .font(.system(size: 16))
                    .foregroundColor(tint)
            }
            if showNotificationDot {
                Circle()
                    .fill(Color.primaryOrange)
                    .frame(width: 8, height: 8)
                    .offset(x: -2, y: 2)
            }
        }
    }

    // MARK: - Helper Methods
    private func primaryActionInfo(for step: OnboardingStep) -> (String, () -> Void) {
        switch step {
        case .welcome:
            return ("Sign In", { viewModel.handleAction(.next) })
        case .emailEntry:
            return ("Continue", { viewModel.handleAction(.next) })
        case .signIn:
            return ("Sign In", { viewModel.handleAction(.next) })
        case .signUp:
            return ("Continue", { viewModel.handleAction(.next) })
        case .confirmCode:
            return ("Confirm Code", { viewModel.handleAction(.next) })
        case .createAccount:
            return ("Continue", { viewModel.handleAction(.next) })
        case .citizenship, .phoneNumber, .employmentStatus, .employmentDetails, .employerAddress, .workDetails, .wealthSource, .taxIdentificationNumber:
            return ("Next Step", { viewModel.handleAction(.next) })
        case .investmentAmount:
            return ("Next step", { viewModel.handleAction(.next) })
        case .verifyAccount:
            return ("Start Verification", { viewModel.handleAction(.startVerification) })
        case .verifyIdentity:
            return ("Start Verification", { viewModel.handleAction(.startVerification) })
        case .referralCode:
            if viewModel.userData.referralCodeApplied {
                return ("Continue", { viewModel.handleAction(.next) })
            }
            return ("Apply", { viewModel.handleAction(.applyReferralCode) })
        case .marketingConsent:
            return ("Continue", { viewModel.handleAction(.next) })
        case .notifications:
            return ("Enable Notifications", { viewModel.handleAction(.allowNotifications) })
        case .loading:
            return ("Loading...", {})
        case .verified:
            return ("Proceed To Checkout", { viewModel.handleAction(.next) })
        case .forgotPassword:
            return ("Request reset link", { viewModel.handleAction(.requestResetLink) })
        case .resetLinkSent:
            return ("Back to Login", { viewModel.handleAction(.backToLogin) })
        case .createPassword:
            return ("Submit", { viewModel.handleAction(.submitPassword) })
        case .termsAndConditions:
            return ("Accept And Continue", { viewModel.handleAction(.acceptTerms) })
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
        OnboardingView(configuration: OnboardingConfiguration(flowType: .unified))
    }
}
