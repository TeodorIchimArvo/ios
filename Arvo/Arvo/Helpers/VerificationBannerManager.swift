//
//  VerificationBannerManager.swift
//  Arvo
//
//  Created by Konrad on 02.11.2025.
//

import SwiftUI
import Combine
import Networking

@MainActor
public class VerificationBannerManager: ObservableObject {
    // MARK: - Published Properties
    @Published public var shouldShowBanner: Bool = false
    
    // MARK: - Private Properties
    private var cancellables = Set<AnyCancellable>()
    private let authService = AuthService.shared
    private let databaseService = DatabaseService.shared
    
    // MARK: - Singleton
    public static let shared = VerificationBannerManager()
    
    private init() {
        setupAuthListener()
    }
    
    // MARK: - Private Methods
    private func setupAuthListener() {
        // Listen for authentication changes
        authService.$isAuthenticated
            .sink { [weak self] isAuthenticated in
                if isAuthenticated {
                    Task { @MainActor [weak self] in
                        await self?.checkVerificationStatus()
                    }
                } else {
                    self?.shouldShowBanner = false
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Public Methods
    
    /// Check if the user needs to complete verification
    public func checkVerificationStatus() async {
        guard authService.isAuthenticated,
              let userId = authService.currentUser?.id else {
            shouldShowBanner = false
            return
        }
        
        do {
            // Fetch user's profile
            let profile = try await databaseService.fetchProfile(userId: userId)
            
            // Show banner if user is not verified
            let isVerified = profile?.kycStatus == .verified
            let onboardingCompleted = OnboardingManager.shared.onboardingCompleted
            
            // Show banner only if:
            // 1. Onboarding is completed
            // 2. User is not verified
            try await Task.sleep(nanoseconds: 1_750_000_000)
            withAnimation(.easeInOut(duration: 0.3)) {
                shouldShowBanner = onboardingCompleted && !isVerified
            }
            
            print("📋 Verification Banner: onboarding=\(onboardingCompleted), verified=\(isVerified), showing=\(shouldShowBanner)")
        } catch {
            print("❌ Failed to fetch profile for verification check: \(error.localizedDescription)")
            // If profile fetch fails, assume not verified and show banner
            withAnimation(.easeInOut(duration: 0.3)) {
                shouldShowBanner = OnboardingManager.shared.onboardingCompleted
            }
        }
    }
    
    /// Manually dismiss the banner (but it will reappear on next app open if still not verified)
    public func dismissBanner() {
        withAnimation {
            shouldShowBanner = false
        }
    }
    
    /// Start the verification flow and dismiss banner
    public func startVerification() {
        print("🎯 VerificationBannerManager - Starting verification flow")
        dismissBanner()
        OnboardingManager.shared.startVerificationFlow()
        print("   - Verification flow initiated")
        print("   - isOnboardingPresented: \(OnboardingManager.shared.isOnboardingPresented)")
        print("   - currentFlow: \(OnboardingManager.shared.currentFlow)")
    }
}

