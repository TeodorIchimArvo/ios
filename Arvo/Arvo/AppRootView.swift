//
//  AppRootView.swift
//  Arvo
//
//  Created by Farid Shabonov on 15.01.2025.
//

import SwiftUI
import DesignSystem
import Networking

struct AppRootView: View {
    @EnvironmentObject private var authService: AuthService
    @EnvironmentObject private var onboardingManager: OnboardingManager
    @StateObject private var verificationManager = VerificationBannerManager.shared
    @State private var isInitialized = false
    @State private var selectedTab: AppTab = .properties
    
    var body: some View {
        ZStack {
            if !isInitialized {
                // Show loading screen while checking auth state
                LoadingView()
            } else {
                // Always render TabsHolderView - it stays loaded
                TabsHolderView(selectedTab: $selectedTab)
                    .blur(radius: shouldShowOnboarding ? 8 : 0)
                    .allowsHitTesting(!shouldShowOnboarding)
                    .animation(.easeInOut(duration: 0.3), value: shouldShowOnboarding)
                    .onAppear {
                        // Check verification status when main app appears
                        if !shouldShowOnboarding {
                            Task {
                                await VerificationBannerManager.shared.checkVerificationStatus()
                            }
                        }
                    }
                    .onChange(of: shouldShowOnboarding) { _, showingOnboarding in
                        // Check verification status when onboarding completes
                        if !showingOnboarding {
                            Task {
                                await VerificationBannerManager.shared.checkVerificationStatus()
                            }
                        }
                    }
                
                // Onboarding overlay
                if shouldShowOnboarding {
                    // Light overlay for better contrast
                    Rectangle()
                        .fill(Color.gray.opacity(0.25))
                        .ignoresSafeArea()
                        .transition(.opacity)
                    
                    // Onboarding on top
                    OnboardingView(
                        configuration: onboardingManager.getConfiguration(
                            for: onboardingManager.currentFlow
                        )
                    )
                    .transition(.opacity)
                    .onDisappear {
                        handleOnboardingCompletion()
                    }
                }

                // Verification progress popup overlay
                if verificationManager.showProgressPopup {
                    VerificationProgressPopup(
                        state: verificationManager.popupState,
                        onClose: {
                            verificationManager.closePopupShowToast()
                        },
                        onProceed: {
                            verificationManager.dismissPopup()
                        },
                        onRetry: {
                            verificationManager.dismissPopup()
                            verificationManager.suppressUntilNextLaunch()
                            verificationManager.startVerification()
                        }
                    )
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(100)
                }

                // KYC notice sheets (Not Verified / Document Expiring / Frozen)
                if let noticeKind = verificationManager.activeNoticeSheet {
                    KYCNoticeSheet(type: noticeKind.toType(manager: verificationManager))
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .zIndex(99)
                }
            }
        }
        .preferredColorScheme(.light) // Force light mode
        .confettiOverlay()
        .onAppear {
            checkAppState()
        }
        .onChange(of: authService.isAuthenticated) { _, isAuthenticated in
            // Re-evaluate app state when authentication changes
            if isInitialized {
                checkAppState()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .userShouldLogOut)) { _ in
            // Switch to properties tab so it's visible behind the onboarding overlay,
            // then clear the Supabase session. Existing isAuthenticated handler routes
            // back to onboarding.
            selectedTab = .properties
            Task {
                try? await authService.signOut()
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var shouldShowOnboarding: Bool {
        // Show onboarding if:
        // 1. Onboarding is currently presented (including verification flow), OR
        // 2. Onboarding has never been completed, OR
        // 3. User is not authenticated
        return onboardingManager.isOnboardingPresented || !onboardingManager.onboardingCompleted || !authService.isAuthenticated
    }
    
    // MARK: - Private Methods
    
    private func checkAppState() {
        // Small delay to ensure auth state is properly initialized
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            // Debug logging - check initial state
            print("🔍 AppRootView - checkAppState:")
            print("   - isAuthenticated: \(self.authService.isAuthenticated)")
            print("   - currentUser: \(self.authService.currentUser?.email ?? "None")")
            print("   - onboardingCompleted: \(self.onboardingManager.onboardingCompleted)")
            print("   - shouldShowOnboarding: \(self.shouldShowOnboarding)")

            // Use unified flow for all new authentication scenarios
            // The unified flow handles both new and existing users
            if self.authService.isAuthenticated {
                if self.onboardingManager.onboardingCompleted {
                    // User is authenticated and has completed onboarding - already logged in
                    print("🔍 AppRootView - User authenticated with completed onboarding")
                    // Keep current flow, no need to change
                } else {
                    // User is authenticated but hasn't completed onboarding - use unified flow
                    if self.onboardingManager.currentFlow != .unified && self.onboardingManager.currentFlow != .verification {
                        print("🔍 AppRootView - User authenticated but onboarding not completed, using unified flow")
                        self.onboardingManager.currentFlow = .unified
                    }
                }
            } else {
                // User is not authenticated - use unified flow for all cases
                if self.onboardingManager.currentFlow != .unified && self.onboardingManager.currentFlow != .verification {
                    print("🔍 AppRootView - User not authenticated, using unified flow")
                    self.onboardingManager.currentFlow = .unified
                }
            }
            
            // Verify authentication status
            Task {
                do {
                    let isAuth = try await self.authService.checkAuthenticationStatus()
                    print("   - Auth check result: \(isAuth)")
                    
                    // Update initialized state after auth check
                    await MainActor.run {
                        let isFirstCheck = !self.isInitialized
                        self.isInitialized = true

                        if isFirstCheck && self.authService.isAuthenticated && !self.onboardingManager.onboardingCompleted {
                            // App relaunch with a persisted session (legacy user, or
                            // onboarding flag was lost). Mark complete so the overlay
                            // doesn't appear. NEVER mark complete on subsequent auth
                            // changes (e.g. mid-flow OTP confirmation) — that would
                            // race against the onboarding flow itself.
                            print("   - User already authenticated on launch, marking onboarding as completed")
                            self.onboardingManager.completeOnboarding()
                        } else if !self.authService.isAuthenticated && self.onboardingManager.onboardingCompleted {
                            // If user is not authenticated and onboarding is completed,
                            // reset onboarding to show it again
                            print("   - Resetting onboarding (user not authenticated)")
                            self.onboardingManager.resetOnboarding()
                        }
                    }
                } catch {
                    print("   - Auth check failed: \(error.localizedDescription)")
                    await MainActor.run {
                        self.isInitialized = true
                    }
                }
            }
        }
    }
    
    private func handleOnboardingCompletion() {
        // This will be called when onboarding is dismissed
        // The onboarding completion is handled by the OnboardingManager
        // when the user successfully completes the flow
    }
}

// MARK: - Loading View
struct LoadingView: View {
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                ProgressView()
                    .scaleEffect(1.2)
                    .tint(.primaryOrange)
                
                Text("Loading...")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.darkGray)
            }
        }
    }
}

#Preview {
    AppRootView()
        .environmentObject(AuthService.shared)
        .environmentObject(OnboardingManager.shared)
}
