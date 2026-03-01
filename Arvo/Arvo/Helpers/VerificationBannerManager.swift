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
    @Published var activeToast: VerificationToastType?
    @Published var showProgressPopup: Bool = false
    @Published var popupState: VerificationPopupState = .inProgress

    // MARK: - Private Properties
    private var cancellables = Set<AnyCancellable>()
    private let authService = AuthService.shared
    private let databaseService = DatabaseService.shared
    private var pollingTask: Task<Void, Never>?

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
                    self?.activeToast = nil
                    self?.showProgressPopup = false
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
        dismissToast()
        OnboardingManager.shared.startVerificationFlow()
        print("   - Verification flow initiated")
        print("   - isOnboardingPresented: \(OnboardingManager.shared.isOnboardingPresented)")
        print("   - currentFlow: \(OnboardingManager.shared.currentFlow)")
    }

    // MARK: - Popup & Toast Flow Methods

    /// Show the "Verification in Progress" popup after KYC steps complete
    public func showVerificationProgressPopup() {
        print("🔄 VerificationBannerManager - Showing progress popup")
        popupState = .inProgress
        withAnimation(.easeInOut(duration: 0.3)) {
            showProgressPopup = true
        }
        // Start polling for verification result
        startPollingVerificationStatus()
    }

    /// Close the popup and show the in-progress toast instead
    public func closePopupShowToast() {
        print("🔄 VerificationBannerManager - Closing popup, showing toast")
        withAnimation(.easeInOut(duration: 0.3)) {
            showProgressPopup = false
        }
        withAnimation(.easeInOut(duration: 0.3)) {
            activeToast = .inProgress
        }
        // Keep polling — it's already running
    }

    /// Transition the popup to the "complete" state
    public func showCompletePopup() {
        print("✅ VerificationBannerManager - Verification complete (popup)")
        stopPolling()
        withAnimation(.easeInOut(duration: 0.3)) {
            popupState = .complete
        }
    }

    /// Show the failed toast
    public func showFailedToast() {
        print("❌ VerificationBannerManager - Verification failed (toast)")
        stopPolling()
        withAnimation(.easeInOut(duration: 0.3)) {
            showProgressPopup = false
            activeToast = .failed
        }
    }

    /// Dismiss any active toast
    public func dismissToast() {
        withAnimation(.easeInOut(duration: 0.3)) {
            activeToast = nil
        }
    }

    /// Dismiss the popup entirely (e.g. after "Proceed To Checkout")
    public func dismissPopup() {
        withAnimation(.easeInOut(duration: 0.3)) {
            showProgressPopup = false
        }
        stopPolling()
    }

    // MARK: - Polling

    private func startPollingVerificationStatus() {
        stopPolling()
        pollingTask = Task { [weak self] in
            // Poll every 3 seconds, up to ~60 seconds
            for _ in 0..<20 {
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                guard !Task.isCancelled else { return }

                guard let self,
                      let userId = self.authService.currentUser?.id else { return }

                do {
                    let profile = try await self.databaseService.fetchProfile(userId: userId)
                    let status = profile?.kycStatus

                    if status == .verified {
                        await MainActor.run {
                            if self.showProgressPopup {
                                self.showCompletePopup()
                            } else {
                                // Popup was closed — transition toast to complete
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    self.activeToast = .complete
                                }
                                self.stopPolling()
                                // Auto-dismiss complete toast after 5 seconds
                                Task {
                                    try? await Task.sleep(nanoseconds: 5_000_000_000)
                                    await MainActor.run {
                                        if self.activeToast == .complete {
                                            self.dismissToast()
                                        }
                                    }
                                }
                            }
                        }
                        return
                    } else if status == .rejected {
                        await MainActor.run {
                            self.showFailedToast()
                        }
                        return
                    }
                } catch {
                    print("⚠️ Polling verification status failed: \(error.localizedDescription)")
                }
            }

            // Polling timed out — show failed toast
            await MainActor.run { [weak self] in
                guard let self else { return }
                self.showFailedToast()
            }
        }
    }

    private func stopPolling() {
        pollingTask?.cancel()
        pollingTask = nil
    }
}
