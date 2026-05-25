//
//  KycSettingsView.swift
//  Arvo
//

import SwiftUI
import DesignSystem
import Networking

struct KycSettingsView: View {
    @ObservedObject private var verificationManager = VerificationBannerManager.shared

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                disclaimerSection
                actionsSection
                popupTriggerSection
                sheetTriggerSection
                toastTriggerSection
                resetSection
            }
            .padding(16)
        }
        .background(Color.uiBackground)
        .navigationTitle("KYC Settings")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var disclaimerSection: some View {
        Text("Triggers render the corresponding UI directly. Production KYC dispatch is unaffected — these buttons do not alter backend state.")
            .font(.blinker(size: 12))
            .foregroundColor(.sand5)
            .padding(.horizontal, 4)
    }

    private var actionsSection: some View {
        section(title: "Actions") {
            triggerStack {
                triggerRow("Run KYC Verification") {
                    OnboardingManager.shared.startOnboarding(flow: .verification)
                }
                triggerRow("Reset KYC applicant (start from scratch)") {
                    Task { await resetKyc() }
                }
            }
        }
    }

    @MainActor
    private func resetKyc() async {
        do {
            try await EdgeFunctionsService.shared.resetKycApplicant()
            verificationManager.resetLocalKycState()
            print("✅ KYC applicant reset; local state cleared")
        } catch {
            print("⚠️ KYC reset failed: \(error.localizedDescription)")
        }
    }

    private var popupTriggerSection: some View {
        section(title: "Verification Popups") {
            triggerStack {
                triggerRow("In-Progress popup") { verificationManager.showVerificationProgressPopup() }
                triggerRow("Verification Issue (retry)") { verificationManager.showVerificationIssuePopup() }
                triggerRow("Verification Issue (escalated)") { verificationManager.showVerificationIssueEscalatedPopup() }
                triggerRow("Verification Complete") { verificationManager.showCompletePopup() }
            }
        }
    }

    private var sheetTriggerSection: some View {
        section(title: "Notice Sheets") {
            triggerStack {
                triggerRow("Not Verified Yet") { verificationManager.showNotVerifiedYetSheet() }
                triggerRow("Document Expiring") { verificationManager.showDocumentExpiringSheet() }
                triggerRow("Account Frozen") { verificationManager.showAccountFrozenSheet() }
            }
        }
    }

    private var toastTriggerSection: some View {
        section(title: "Toasts") {
            triggerStack {
                triggerRow("KYC in progress (toast)") {
                    verificationManager.activeToast = .inProgress
                }
                triggerRow("Verification Failed (retry)") { verificationManager.showFailedToast() }
                triggerRow("Verification Failed (escalated)") { verificationManager.showFailedEscalatedToast() }
                triggerRow("Service Unavailable") { verificationManager.showServiceUnavailableToast() }
            }
        }
    }

    private var resetSection: some View {
        Button(action: {
            verificationManager.dismissBanner()
            verificationManager.dismissToast()
            verificationManager.dismissNoticeSheet()
            verificationManager.dismissPopup()
        }) {
            Text("Dismiss all KYC UI")
                .font(.blinkerSemiBold(size: 14))
                .foregroundColor(.destructiveBurgundy)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.white)
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.destructiveBurgundy.opacity(0.4), lineWidth: 1)
                }
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding(.top, 8)
    }

    private func section<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.blinkerBold(size: 16))
                .foregroundColor(.textVeryDarkGray)
                .padding(.leading, 4)
            content()
        }
    }

    private func triggerStack<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0) { content() }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.outline1.opacity(0.4), lineWidth: 1)
            }
    }

    private func triggerRow(_ title: String, action: @escaping () -> Void) -> some View {
        VStack(spacing: 0) {
            Button(action: action) {
                HStack {
                    Text(title)
                        .font(.blinker(size: 14))
                        .foregroundColor(.textVeryDarkGray)
                    Spacer()
                    Image(systemName: "play.circle")
                        .font(.system(size: 16))
                        .foregroundColor(.primaryOrange)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}
