//
//  VerificationToastView.swift
//  Arvo
//
//  Created by Konrad on 01.03.2026.
//

import SwiftUI
import DesignSystem

enum VerificationToastType {
    case inProgress
    case complete
    case failed
    case serviceUnavailable

    var title: String {
        switch self {
        case .inProgress: return "Verification in progress"
        case .complete: return "Verification complete"
        case .failed: return "Verification failed"
        case .serviceUnavailable: return "Service Unavailable"
        }
    }

    var subtitle: String {
        switch self {
        case .inProgress: return "You may close this page and navigate to Arvo for the final status"
        case .complete: return "Your identity has been successfully verified."
        case .failed: return "Please try again"
        case .serviceUnavailable: return "We are unable to offer Arvo services to you. Contact support for more information"
        }
    }

    var iconBackgroundColor: Color {
        switch self {
        case .inProgress: return .uiBackground
        case .complete: return Color.secondaryGreen4.opacity(0.5)
        case .failed, .serviceUnavailable: return Color(red: 1, green: 0.72, blue: 0.59).opacity(0.5)
        }
    }

    var titleSize: CGFloat {
        switch self {
        case .inProgress: return 18
        default: return 18
        }
    }
}

struct VerificationToastView: View {
    let type: VerificationToastType
    let onDismiss: () -> Void
    var onRetry: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: type == .inProgress ? 12 : 8) {
            // Icon
            iconView
                .frame(width: 44, height: 44)
                .background(type.iconBackgroundColor)
                .cornerRadius(8)

            // Text
            VStack(alignment: .leading, spacing: 2) {
                Text(type.title)
                    .font(.blinkerSemiBold(size: type.titleSize))
                    .foregroundColor(.textVeryDarkGray)

                if type == .failed {
                    Button {
                        onRetry?()
                    } label: {
                        Text(type.subtitle)
                            .font(.blinkerSemiBold(size: 16))
                            .foregroundColor(.textDarkBrownGray)
                            .underline()
                    }
                } else {
                    Text(type.subtitle)
                        .font(.blinker(size: type == .inProgress ? 16 : 14))
                        .foregroundColor(.textDarkBrownGray)
                }
            }

            Spacer(minLength: 0)

            // Close button
            Button {
                onDismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.textDarkBrownGray)
                    .frame(width: 44, height: 44)
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.04), radius: 1, x: 0, y: 1)
        .shadow(color: .black.opacity(0.04), radius: 3, x: 0, y: 3)
        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 6)
        .shadow(color: .black.opacity(0.04), radius: 10, x: 0, y: 10)
        .shadow(color: .black.opacity(0.04), radius: 20, x: 0, y: 20)
        .padding(.horizontal, 8)
    }

    @ViewBuilder
    private var iconView: some View {
        switch type {
        case .inProgress:
            ProgressView()
                .tint(.primaryOrange)
        case .complete:
            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 16))
                .foregroundColor(.secondaryGreen2)
        case .failed:
            Image(systemName: "exclamationmark.circle.fill")
                .font(.system(size: 16))
                .foregroundColor(Color(red: 1, green: 0.43, blue: 0.25))
        case .serviceUnavailable:
            Image(systemName: "wifi.slash")
                .font(.system(size: 16))
                .foregroundColor(Color(red: 1, green: 0.43, blue: 0.25))
        }
    }
}

#Preview("In Progress") {
    ZStack {
        Color.gray.opacity(0.3).ignoresSafeArea()
        VStack {
            Spacer()
            VerificationToastView(type: .inProgress, onDismiss: {})
                .padding(.bottom, 80)
        }
    }
}

#Preview("Complete") {
    ZStack {
        Color.gray.opacity(0.3).ignoresSafeArea()
        VStack {
            Spacer()
            VerificationToastView(type: .complete, onDismiss: {})
                .padding(.bottom, 80)
        }
    }
}

#Preview("Failed") {
    ZStack {
        Color.gray.opacity(0.3).ignoresSafeArea()
        VStack {
            Spacer()
            VerificationToastView(type: .failed, onDismiss: {}, onRetry: {})
                .padding(.bottom, 80)
        }
    }
}
