//
//  VerificationProgressPopup.swift
//  Arvo
//

import SwiftUI
import DesignSystem

enum VerificationPopupState {
    case inProgress
    case complete
    case verificationIssue            // single failure - retry available
    case verificationIssueEscalated   // escalated - manual review
}

struct VerificationProgressPopup: View {
    let state: VerificationPopupState
    let onClose: () -> Void
    var onProceed: (() -> Void)? = nil
    var onRetry: (() -> Void)? = nil

    var body: some View {
        ZStack {
            Color.black.opacity(0.24)
                .ignoresSafeArea()
                .onTapGesture {
                    if state == .verificationIssue || state == .verificationIssueEscalated {
                        onClose()
                    }
                }

            KYCSheetContainer {
                VStack(alignment: .center, spacing: 16) {
                    iconView
                        .padding(.top, 8)

                    Text(title)
                        .font(.blinkerSemiBold(size: 30))
                        .tracking(-1)
                        .foregroundColor(KYCColors.sand2)
                        .multilineTextAlignment(.center)

                    Text(subtitle)
                        .font(.blinker(size: 16))
                        .foregroundColor(KYCColors.sand4)
                        .multilineTextAlignment(.center)
                        .padding(.bottom, 8)

                    buttonView
                }
                .padding(.horizontal, 16)
            }
        }
    }

    // MARK: - Icon

    @ViewBuilder
    private var iconView: some View {
        switch state {
        case .inProgress:
            ProgressView()
                .controlSize(.large)
                .tint(KYCColors.warningBase)
                .scaleEffect(1.4)
                .frame(width: 56, height: 56)
                .background(Circle().fill(KYCColors.warningLighter))
        case .complete:
            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 26))
                .foregroundColor(KYCColors.successDark)
                .frame(width: 56, height: 56)
                .background(Circle().fill(KYCColors.successLighter))
        case .verificationIssue, .verificationIssueEscalated:
            Image(systemName: "doc.text.fill")
                .font(.system(size: 24))
                .foregroundColor(KYCColors.infoBase)
                .frame(width: 56, height: 56)
                .background(Circle().fill(KYCColors.infoLighter))
        }
    }

    // MARK: - Text

    private var title: String {
        switch state {
        case .inProgress: return "Your KYC is in progress"
        case .complete: return "Verification complete"
        case .verificationIssue, .verificationIssueEscalated: return "Verification Issue"
        }
    }

    private var subtitle: String {
        switch state {
        case .inProgress:
            return "You may close this page and navigate to Arvo for the final status"
        case .complete:
            return "Your identity has been successfully verified"
        case .verificationIssue:
            return "There was an issue with your verification."
        case .verificationIssueEscalated:
            return "There was an issue with your verification. Our team will review it and reach out to you shortly."
        }
    }

    // MARK: - Button

    @ViewBuilder
    private var buttonView: some View {
        switch state {
        case .inProgress:
            KYCSecondaryButton(title: "Close", action: onClose)
        case .complete:
            KYCPrimaryButton(title: "Proceed To Checkout", isEnabled: true) {
                onProceed?() ?? onClose()
            }
        case .verificationIssue:
            KYCTryAgainButton(title: "Try Again") {
                onRetry?() ?? onClose()
            }
        case .verificationIssueEscalated:
            KYCSecondaryButton(title: "Close", action: onClose)
        }
    }
}

#Preview("In Progress") {
    VerificationProgressPopup(state: .inProgress, onClose: {})
}

#Preview("Complete") {
    VerificationProgressPopup(state: .complete, onClose: {}, onProceed: {})
}

#Preview("Verification Issue") {
    VerificationProgressPopup(state: .verificationIssue, onClose: {}, onRetry: {})
}

#Preview("Verification Issue Escalated") {
    VerificationProgressPopup(state: .verificationIssueEscalated, onClose: {})
}
