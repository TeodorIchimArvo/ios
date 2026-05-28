//
//  ToastView.swift
//  DesignSystem
//

import SwiftUI

/// Presentational view for a `Toast`.
///
/// - `.success` / `.failure` render a white card matched to the onboarding
///   `VerificationToastView` anatomy: 44×44 pastel-tinted icon tile, Blinker
///   typography, soft layered shadows, and an `xmark` dismiss button.
/// - `.info` renders a compact dark capsule (no title, no dismiss button) —
///   used for one-shot acknowledgements like "Coming soon" or "Copied".
///
/// The slide-up transition is owned by the overlay modifier, not this view,
/// so callers that embed `ToastView` directly stay in control of how it
/// animates in.
public struct ToastView: View {
    let toast: Toast
    let onDismiss: () -> Void

    public init(toast: Toast, onDismiss: @escaping () -> Void = {}) {
        self.toast = toast
        self.onDismiss = onDismiss
    }

    public var body: some View {
        switch toast.style {
        case .success, .failure: card
        case .info: capsule
        }
    }

    // MARK: - Card layout (success / failure)

    private var card: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                iconTile

                VStack(alignment: .leading, spacing: 2) {
                    if let title = toast.title {
                        Text(title)
                            .font(.blinkerSemiBold(size: 18))
                            .foregroundColor(.sand2)
                    }
                    Text(toast.message)
                        .font(.blinker(size: 14))
                        .foregroundColor(.sand4)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 0)

                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.sand5)
                        .frame(width: 24, height: 24)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(16)
        // Five layered shadows for soft depth — mirrors the KYC toast.
        .shadow(color: .black.opacity(0.04), radius: 1, x: 0, y: 1)
        .shadow(color: .black.opacity(0.04), radius: 3, x: 0, y: 3)
        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 6)
        .shadow(color: .black.opacity(0.04), radius: 10, x: 0, y: 10)
        .shadow(color: .black.opacity(0.04), radius: 20, x: 0, y: 20)
        .padding(.horizontal, 12)
        .padding(.bottom, 12)
    }

    private var iconTile: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(iconBackground)
                .frame(width: 44, height: 44)
            Image(systemName: iconName)
                .font(.system(size: 18))
                .foregroundColor(iconGlyphColor)
        }
    }

    private var iconName: String {
        switch toast.style {
        case .success: return "checkmark.shield.fill"
        case .failure: return "exclamationmark.shield.fill"
        case .info: return ""
        }
    }

    /// Mirrors the onboarding palette: success uses the green pair, failure
    /// uses the warning (orange) pair. Same "needs attention" semantics as
    /// the KYC failure states.
    private var iconBackground: Color {
        switch toast.style {
        case .success: return .successLighter
        case .failure: return .warningLighter
        case .info: return .clear
        }
    }

    private var iconGlyphColor: Color {
        switch toast.style {
        case .success: return .successDark
        case .failure: return .warningBase
        case .info: return .clear
        }
    }

    // MARK: - Capsule layout (info)

    private var capsule: some View {
        Text(toast.message)
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color.textVeryDarkGray)
            .clipShape(Capsule())
            .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
            .padding(.horizontal, 12)
            .padding(.bottom, 24)
    }
}
