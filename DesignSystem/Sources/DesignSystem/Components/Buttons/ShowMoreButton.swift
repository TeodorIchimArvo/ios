//
//  ShowMoreButton.swift
//  DesignSystem
//

import SwiftUI

/// Full-width tertiary button used to incrementally reveal more items in a
/// paginated list (e.g. the Wallet activity list or the Rewards activity
/// list). The visual spec matches the Figma handoff node `501:154504`:
/// light off-white fill, soft hairline border, 12pt corner radius, Blinker
/// SemiBold 16pt label, no icon.
///
/// When `isLoading` is `true`, a circular `ProgressView` is rendered in place
/// of the label and the button ignores taps and the press gesture.
public struct ShowMoreButton: View {

    // MARK: - Properties

    private let title: String
    private let isLoading: Bool
    private let action: () -> Void

    @State private var isPressed = false

    // MARK: - Initialization

    /// Creates a show-more button.
    /// - Parameters:
    ///   - title: The label rendered when not loading. Defaults to `"Show More"`.
    ///   - isLoading: When `true`, shows a spinner and disables interaction.
    ///   - action: The closure invoked on tap when not loading.
    public init(
        title: String = "Show More",
        isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.isLoading = isLoading
        self.action = action
    }

    // MARK: - Body

    public var body: some View {
        Button(action: handleTap) {
            label
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .padding(.horizontal, 20)
                .background(Color.cardBackgroundLight)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.strokeSoft200, lineWidth: 1)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: isPressed)
        .onLongPressGesture(
            minimumDuration: 0,
            maximumDistance: .infinity,
            pressing: handlePressing,
            perform: {}
        )
    }

    // MARK: - Private

    @ViewBuilder
    private var label: some View {
        ZStack {
            Text(title)
                .font(.blinkerSemiBold(size: 16))
                .foregroundStyle(Color.textVeryDarkGray)
                .opacity(isLoading ? 0 : 1)

            if isLoading {
                ProgressView()
                    .progressViewStyle(.circular)
                    .tint(Color.textVeryDarkGray)
            }
        }
    }

    private func handleTap() {
        guard !isLoading else { return }
        action()
    }

    private func handlePressing(_ pressing: Bool) {
        guard !isLoading else { return }
        isPressed = pressing
    }
}

// MARK: - Preview

struct ShowMoreButton_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            ShowMoreButton(title: "Show More") {}
            ShowMoreButton(title: "Loading…", isLoading: true) {}
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .previewLayout(.sizeThatFits)
    }
}
