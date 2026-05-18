//
//  VerificationToastView.swift
//  Arvo
//

import SwiftUI
import DesignSystem

enum VerificationToastType: Equatable {
    case inProgress
    case complete
    case failedRetry
    case failedEscalated
    case serviceUnavailable

    var title: String {
        switch self {
        case .inProgress: return "KYC in progress"
        case .complete: return "Verification complete"
        case .failedRetry, .failedEscalated: return "Verification failed"
        case .serviceUnavailable: return "Service Unavailable"
        }
    }

    var subtitle: String {
        switch self {
        case .inProgress: return "You may close this page and navigate to Arvo for the final status"
        case .complete: return "Your identity has been successfully verified."
        case .failedRetry: return "Something went wrong"
        case .failedEscalated: return "Customer support will contact you to proceed with the KYC process."
        case .serviceUnavailable: return "We are unable to offer Arvo services to you. Contact support for more information"
        }
    }
}

struct VerificationToastView: View {
    let type: VerificationToastType
    let onDismiss: () -> Void
    var onAction: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                iconView

                VStack(alignment: .leading, spacing: 2) {
                    Text(type.title)
                        .font(.blinkerSemiBold(size: 18))
                        .foregroundColor(KYCColors.sand2)

                    Text(type.subtitle)
                        .font(.blinker(size: 14))
                        .foregroundColor(KYCColors.sand4)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)

                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(KYCColors.sand5)
                        .frame(width: 24, height: 24)
                }
                .buttonStyle(.plain)
            }

            if let actionConfig = primaryAction {
                Button(action: { onAction?() }) {
                    HStack(spacing: 6) {
                        if let icon = actionConfig.icon {
                            Image(systemName: icon)
                                .font(.system(size: 14, weight: .semibold))
                        }
                        Text(actionConfig.title)
                            .font(.blinkerSemiBold(size: 14))
                    }
                    .foregroundColor(KYCColors.sand2)
                    .padding(.horizontal, 14)
                    .frame(height: 32)
                    .overlay {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(KYCColors.strokeSoft200, lineWidth: 1)
                    }
                }
                .buttonStyle(.plain)
                .padding(.leading, 56)
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.04), radius: 1, x: 0, y: 1)
        .shadow(color: .black.opacity(0.04), radius: 3, x: 0, y: 3)
        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 6)
        .shadow(color: .black.opacity(0.04), radius: 10, x: 0, y: 10)
        .shadow(color: .black.opacity(0.04), radius: 20, x: 0, y: 20)
        .padding(.horizontal, 12)
    }

    @ViewBuilder
    private var iconView: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(iconBackgroundColor)
                .frame(width: 44, height: 44)
            iconForeground
        }
    }

    @ViewBuilder
    private var iconForeground: some View {
        switch type {
        case .inProgress:
            ProgressView()
                .controlSize(.small)
                .tint(KYCColors.warningBase)
        case .complete:
            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 18))
                .foregroundColor(KYCColors.successDark)
        case .failedRetry, .failedEscalated, .serviceUnavailable:
            Image(systemName: "doc.text.fill")
                .font(.system(size: 18))
                .foregroundColor(KYCColors.warningBase)
        }
    }

    private var iconBackgroundColor: Color {
        switch type {
        case .inProgress, .failedRetry, .failedEscalated, .serviceUnavailable:
            return KYCColors.warningLighter
        case .complete:
            return KYCColors.successLighter
        }
    }

    private var primaryAction: (title: String, icon: String?)? {
        switch type {
        case .inProgress:
            return ("Resume Verification", nil)
        case .failedRetry:
            return ("Try Again", "arrow.clockwise")
        case .complete, .failedEscalated, .serviceUnavailable:
            return nil
        }
    }
}

#Preview("In Progress") {
    ZStack {
        Color.gray.opacity(0.3).ignoresSafeArea()
        VStack {
            VerificationToastView(type: .inProgress, onDismiss: {}, onAction: {})
            Spacer()
        }
    }
}

#Preview("Failed Retry") {
    ZStack {
        Color.gray.opacity(0.3).ignoresSafeArea()
        VStack {
            VerificationToastView(type: .failedRetry, onDismiss: {}, onAction: {})
            Spacer()
        }
    }
}

#Preview("Failed Escalated") {
    ZStack {
        Color.gray.opacity(0.3).ignoresSafeArea()
        VStack {
            VerificationToastView(type: .failedEscalated, onDismiss: {})
            Spacer()
        }
    }
}
