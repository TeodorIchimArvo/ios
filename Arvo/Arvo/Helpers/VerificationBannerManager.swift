//
//  VerificationBannerManager.swift
//  Arvo
//
//  Created by Konrad on 02.11.2025.
//

import SwiftUI
import UIKit
import Combine
import Networking

@MainActor
public class VerificationBannerManager: ObservableObject {
    // MARK: - Published Properties
    @Published public var shouldShowBanner: Bool = false
    @Published var activeToast: VerificationToastType?
    @Published var showProgressPopup: Bool = false
    @Published var popupState: VerificationPopupState = .inProgress
    @Published var activeNoticeSheet: KYCNoticeSheetKind?

    /// Latest applicant status from `POST /api/v1/kyc/status`. Authoritative
    /// source of "are they verified yet" — `Profile.kycStatus` from Supabase
    /// lags behind the Sumsub webhook by a few seconds and should not be used
    /// to drive UI gating.
    @Published public private(set) var latestApplicantStatus: KYCApplicantStatus?

    public var isKycApproved: Bool {
        latestApplicantStatus == .approved
    }

    // MARK: - Private Properties
    private var cancellables = Set<AnyCancellable>()
    private let authService = AuthService.shared
    private let databaseService = DatabaseService.shared
    private let edgeFunctionsService = EdgeFunctionsService.shared
    private var pollingTask: Task<Void, Never>?

    // MARK: - One-shot popup persistence
    //
    // The "Your KYC is in progress" sheet and the "Verification complete" sheet are
    // both designed to appear ONCE per user. After the user dismisses either, the
    // persistent toast (for in-progress) takes over, or — for the complete state —
    // we go fully silent and stop checking. Flags are user-scoped so a logout +
    // login as a different account starts fresh.

    private func userScopedKey(_ base: String) -> String? {
        guard let userId = authService.currentUser?.id else { return nil }
        return "\(base)_\(userId.uuidString)"
    }

    private var hasShownInProgressPopup: Bool {
        get {
            guard let key = userScopedKey("kyc_inprogress_popup_shown") else { return false }
            return UserDefaults.standard.bool(forKey: key)
        }
        set {
            guard let key = userScopedKey("kyc_inprogress_popup_shown") else { return }
            UserDefaults.standard.set(newValue, forKey: key)
        }
    }

    private var hasShownApprovedPopup: Bool {
        get {
            guard let key = userScopedKey("kyc_approved_popup_shown") else { return false }
            return UserDefaults.standard.bool(forKey: key)
        }
        set {
            guard let key = userScopedKey("kyc_approved_popup_shown") else { return }
            UserDefaults.standard.set(newValue, forKey: key)
        }
    }

    private var lastSumsubOutcome: SumsubLauncher.DismissOutcome? {
        get {
            guard let key = userScopedKey("kyc_last_sumsub_outcome"),
                  let raw = UserDefaults.standard.string(forKey: key) else { return nil }
            return SumsubLauncher.DismissOutcome(rawValue: raw)
        }
        set {
            guard let key = userScopedKey("kyc_last_sumsub_outcome") else { return }
            if let value = newValue {
                UserDefaults.standard.set(value.rawValue, forKey: key)
                return
            }
            UserDefaults.standard.removeObject(forKey: key)
        }
    }

    func recordSumsubDismiss(_ outcome: SumsubLauncher.DismissOutcome) {
        print("📋 KYC: recording Sumsub dismiss outcome: \(outcome.rawValue)")
        lastSumsubOutcome = outcome
    }

    /// Wipe every persisted KYC flag for the active user so the next
    /// `checkVerificationStatus` cycle dispatches as if the user is new.
    /// Paired with the dev-only `resetKycApplicant()` backend call.
    public func resetLocalKycState() {
        lastSumsubOutcome = nil
        hasShownInProgressPopup = false
        hasShownApprovedPopup = false
        suppressedUntilNextLaunch = false
        clearTransientKYCUI()
    }

    /// Session-scoped flag — when the user taps "Do This Later" in the KYC flow,
    /// we suppress all KYC UI (popups, toasts, banners) for the rest of this app
    /// session. Resets automatically on next app launch (non-persisted).
    private var suppressedUntilNextLaunch: Bool = false

    // MARK: - Singleton
    public static let shared = VerificationBannerManager()

    private init() {
        setupAuthListener()
    }

    /// Call this when user taps "Do This Later" — suppresses all KYC surfaces
    /// for the remainder of this app session.
    public func suppressUntilNextLaunch() {
        print("📋 KYC: suppressed until next app launch (user tapped Do This Later)")
        suppressedUntilNextLaunch = true
        clearTransientKYCUI()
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

    /// Check the user's KYC state on the new backend and dispatch the right UI.
    /// Called automatically on auth, and can be called manually by any screen that
    /// needs to react to the latest applicant state.
    public func checkVerificationStatus() async {
        guard authService.isAuthenticated, authService.currentUser?.id != nil else {
            shouldShowBanner = false
            return
        }

        // Once the user has acknowledged the "Verification complete" popup, we
        // never poll the backend again for them. They're verified — we're done.
        guard !hasShownApprovedPopup else {
            print("📋 KYC: user already verified and acknowledged — skipping check")
            shouldShowBanner = false
            latestApplicantStatus = .approved
            return
        }

        // User tapped "Do This Later" — don't nag them this session.
        guard !suppressedUntilNextLaunch else {
            print("📋 KYC: suppressed for this session — skipping check")
            return
        }

        let onboardingCompleted = OnboardingManager.shared.onboardingCompleted
        guard onboardingCompleted else {
            shouldShowBanner = false
            return
        }

        // Small delay so the banner doesn't pop up the instant the user lands on a screen
        try? await Task.sleep(nanoseconds: 1_750_000_000)

        do {
            let status = try await edgeFunctionsService.postKycStatus()
            print("📋 KYC state from backend: \(status.state) action: \(status.action ?? "-")")
            dispatchUI(for: status)
        } catch NetworkingError.notFound {
            // No applicant yet — user hasn't started KYC. Show the "Get Verified" banner.
            print("📋 No applicant on backend — showing Get Verified banner")
            withAnimation(.easeInOut(duration: 0.3)) {
                shouldShowBanner = true
            }
        } catch {
            print("❌ Failed to fetch /api/v1/kyc/status: \(error.localizedDescription)")
            // Conservative fallback: show the banner so the user can retry
            withAnimation(.easeInOut(duration: 0.3)) {
                shouldShowBanner = true
            }
        }
    }

    /// Public dispatcher: maps a `KYCStatusResponse` (legacy v2) to the right
    /// UI surface. Forwards to the enum-level dispatcher used by both response
    /// shapes (v2 GET and v1 POST).
    public func dispatchUI(for status: KYCStatusResponse) {
        dispatchUI(forStatus: status.applicantStatus, rawState: status.status)
    }

    /// Dispatcher for `KYCStatusV1Response` (Sumsub migration). Same routing
    /// rules as the v2 overload — the `action` field is consumed by the
    /// onboarding view-model to decide whether to open the SDK; routing here
    /// is driven purely by the `state` enum.
    public func dispatchUI(for status: KYCStatusV1Response) {
        dispatchUI(forStatus: status.applicantStatus, rawState: status.state)
    }

    private func dispatchUI(forStatus applicantStatus: KYCApplicantStatus?, rawState: String) {
        latestApplicantStatus = applicantStatus

        // Idempotent shortcut: re-dispatching the same .approved status while the
        // celebratory popup is still on-screen would `clearTransientKYCUI()` it
        // (hide animation) and immediately show it again (show animation).
        // Two redispatches happen by design — once from `handleSumsubDidDismiss`
        // poll, then again from a view's `.task { await checkVerificationStatus }`.
        if applicantStatus == .approved && showProgressPopup && popupState == .complete {
            print("📋 Status: APPROVED — complete popup already on-screen, skipping re-animate")
            return
        }

        clearTransientKYCUI()

        guard let applicantStatus else {
            print("⚠️ Unknown applicant status: \(rawState) — showing Get Verified banner")
            withAnimation(.easeInOut(duration: 0.3)) { shouldShowBanner = true }
            return
        }

        switch applicantStatus {
        case .notStarted, .draft, .termsAccepted, .preScreeningRequired,
             .actionRequired:
            // User accepted T&C / needs to start or resume pre-screening — prompt them.
            print("📋 Status: \(applicantStatus.rawValue) → Get Verified banner")
            withAnimation(.easeInOut(duration: 0.3)) { shouldShowBanner = true }

        case .preScreeningFailed:
            lastSumsubOutcome = nil
            print("📋 Status: PRE_SCREENING_FAILED → Service Unavailable toast")
            showServiceUnavailableToast()

        case .kycInProgress, .eddRequired:
            // Backend says "in progress" but the SDK is the only source of truth
            // for whether the user actually submitted documents. If the last
            // Sumsub session dismissed before submission, surface the Get
            // Verified banner instead — the user still has to upload.
            if lastSumsubOutcome == .didNotSubmit {
                print("📋 Status: \(applicantStatus.rawValue) but last Sumsub dismiss was .didNotSubmit → Get Verified banner")
                withAnimation(.easeInOut(duration: 0.3)) { shouldShowBanner = true }
                return
            }
            if hasShownInProgressPopup {
                print("📋 Status: \(applicantStatus.rawValue) → in-progress toast (popup already seen)")
                withAnimation(.easeInOut(duration: 0.3)) { activeToast = .inProgress }
            } else {
                print("📋 Status: \(applicantStatus.rawValue) → in-progress popup (first time)")
                popupState = .inProgress
                withAnimation(.easeInOut(duration: 0.3)) { showProgressPopup = true }
            }

        case .kycRejected, .additionalVerificationRequired:
            // Definitive backend verdict — invalidate any stale local outcome.
            lastSumsubOutcome = nil
            print("📋 Status: \(applicantStatus.rawValue) → Verification Issue (retry) sheet")
            popupState = .verificationIssue
            withAnimation(.easeInOut(duration: 0.3)) { showProgressPopup = true }

        case .pendingEdd, .eddRejected:
            lastSumsubOutcome = nil
            print("📋 Status: \(applicantStatus.rawValue) → Verification Issue (escalated) sheet")
            popupState = .verificationIssueEscalated
            withAnimation(.easeInOut(duration: 0.3)) { showProgressPopup = true }

        case .approved:
            lastSumsubOutcome = nil
            // Verified. First time we see this we show the celebratory
            // "Verification complete" popup. After the user dismisses it, we
            // mark them as fully done and never show this popup, banner, or
            // toast again — and we stop polling the backend entirely.
            if hasShownApprovedPopup {
                print("📋 Status: APPROVED → silent (popup already acknowledged)")
                withAnimation(.easeInOut(duration: 0.3)) { shouldShowBanner = false }
                stopPolling()
            } else {
                print("📋 Status: APPROVED → Verification complete popup (first time)")
                popupState = .complete
                withAnimation(.easeInOut(duration: 0.3)) { showProgressPopup = true }
            }

        case .frozen:
            lastSumsubOutcome = nil
            print("📋 Status: FROZEN → Account Frozen sheet")
            showAccountFrozenSheet()

        case .reVerificationRequired:
            lastSumsubOutcome = nil
            print("📋 Status: RE_VERIFICATION_REQUIRED → Document Expiring sheet")
            showDocumentExpiringSheet()
        }
    }

    /// Hide all transient KYC UI (popups, sheets, banners). Called before dispatching
    /// a new state so we never end up with two overlapping surfaces.
    private func clearTransientKYCUI() {
        if showProgressPopup { showProgressPopup = false }
        if activeNoticeSheet != nil { activeNoticeSheet = nil }
        if activeToast != nil { activeToast = nil }
        if shouldShowBanner { shouldShowBanner = false }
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

    /// Close the popup and show the in-progress toast instead.
    /// Also marks the popup as "seen" so it won't appear again — only the toast
    /// will surface on subsequent state checks while still in progress.
    public func closePopupShowToast() {
        print("🔄 VerificationBannerManager - Closing popup, showing toast")
        hasShownInProgressPopup = true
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

    /// Show the failed (retry) toast — single failure, user can retry.
    public func showFailedToast() {
        print("❌ VerificationBannerManager - Verification failed (retry toast)")
        stopPolling()
        withAnimation(.easeInOut(duration: 0.3)) {
            showProgressPopup = false
            activeToast = .failedRetry
        }
    }

    /// Show the failed (escalated) toast — close-only, support will reach out.
    public func showFailedEscalatedToast() {
        print("❌ VerificationBannerManager - Verification failed (escalated toast)")
        stopPolling()
        withAnimation(.easeInOut(duration: 0.3)) {
            showProgressPopup = false
            activeToast = .failedEscalated
        }
    }

    /// Transition the popup to the "Verification Issue" state (single failure - retry)
    public func showVerificationIssuePopup() {
        print("⚠️ VerificationBannerManager - Verification issue (retry)")
        stopPolling()
        withAnimation(.easeInOut(duration: 0.3)) {
            popupState = .verificationIssue
            showProgressPopup = true
        }
    }

    /// Transition the popup to the "Verification Issue" escalated state (manual review)
    public func showVerificationIssueEscalatedPopup() {
        print("⚠️ VerificationBannerManager - Verification issue (escalated)")
        stopPolling()
        withAnimation(.easeInOut(duration: 0.3)) {
            popupState = .verificationIssueEscalated
            showProgressPopup = true
        }
    }

    /// Show the "Service Unavailable" toast
    public func showServiceUnavailableToast() {
        print("⛔ VerificationBannerManager - Service unavailable (toast)")
        stopPolling()
        withAnimation(.easeInOut(duration: 0.3)) {
            showProgressPopup = false
            activeToast = .serviceUnavailable
        }
    }

    // MARK: - KYC Notice Sheets (Wallet / Checkout / etc.)

    /// Show the "Account is Not Verified yet" sheet
    public func showNotVerifiedYetSheet() {
        print("📋 VerificationBannerManager - Showing 'Not Verified Yet' sheet")
        withAnimation(.easeInOut(duration: 0.3)) {
            activeNoticeSheet = .notVerifiedYet
        }
    }

    /// Show the "Document Expiring" sheet
    public func showDocumentExpiringSheet() {
        print("📋 VerificationBannerManager - Showing 'Document Expiring' sheet")
        withAnimation(.easeInOut(duration: 0.3)) {
            activeNoticeSheet = .documentExpiring
        }
    }

    /// Show the "Your account was frozen" sheet
    public func showAccountFrozenSheet() {
        print("📋 VerificationBannerManager - Showing 'Account Frozen' sheet")
        withAnimation(.easeInOut(duration: 0.3)) {
            activeNoticeSheet = .accountFrozen
        }
    }

    /// Dismiss any active notice sheet
    public func dismissNoticeSheet() {
        withAnimation(.easeInOut(duration: 0.3)) {
            activeNoticeSheet = nil
        }
    }

    /// Dismiss any active toast
    public func dismissToast() {
        withAnimation(.easeInOut(duration: 0.3)) {
            activeToast = nil
        }
    }

    /// Dismiss the popup entirely (e.g. after "Proceed To Checkout").
    /// If the popup was the "Verification complete" state, mark the user as fully
    /// acknowledged so we never show this popup, banner, or toast again — and
    /// stop all polling. They're verified, we're done.
    public func dismissPopup() {
        if popupState == .complete {
            print("✅ Verification complete popup acknowledged — locking KYC UI off forever")
            hasShownApprovedPopup = true
            // Belt and suspenders: also clear any other transient KYC UI
            shouldShowBanner = false
            activeToast = nil
            activeNoticeSheet = nil
        }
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

// MARK: - KYC Notice Sheet Kind

enum KYCNoticeSheetKind: Identifiable {
    case notVerifiedYet
    case documentExpiring
    case accountFrozen

    var id: String {
        switch self {
        case .notVerifiedYet: return "notVerifiedYet"
        case .documentExpiring: return "documentExpiring"
        case .accountFrozen: return "accountFrozen"
        }
    }

    @MainActor
    func toType(manager: VerificationBannerManager) -> KYCNoticeSheetType {
        switch self {
        case .notVerifiedYet:
            return .notVerifiedYet(
                getVerified: {
                    manager.dismissNoticeSheet()
                    manager.startVerification()
                },
                doThisLater: {
                    manager.dismissNoticeSheet()
                }
            )
        case .documentExpiring:
            return .documentExpiring(
                updateDocuments: {
                    manager.dismissNoticeSheet()
                    manager.startVerification()
                },
                remindLater: {
                    manager.dismissNoticeSheet()
                }
            )
        case .accountFrozen:
            return .accountFrozen(
                contactSupport: {
                    manager.dismissNoticeSheet()
                    if let url = URL(string: "mailto:support@arvo.app") {
                        UIApplication.shared.open(url)
                    }
                }
            )
        }
    }
}
