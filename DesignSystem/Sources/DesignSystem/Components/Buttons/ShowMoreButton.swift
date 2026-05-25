//
//  ShowMoreButton.swift
//  DesignSystem
//

import SwiftUI

/// Full-width tertiary button used to incrementally reveal more items in a
/// paginated list (e.g. the Wallet activity list). The visual spec matches
/// the Figma handoff node `501:154504`: light off-white fill, soft hairline
/// border, 12pt corner radius, Blinker SemiBold 16pt label, no icon.
public struct ShowMoreButton: View {
    private let title: String
    private let action: () -> Void

    @State private var isPressed = false

    public init(title: String = "Show More", action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    public var body: some View {
        Button {
            action()
        } label: {
            Text(title)
                .font(.blinkerSemiBold(size: 16))
                .foregroundStyle(Color.textVeryDarkGray)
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
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: isPressed)
        .onLongPressGesture(
            minimumDuration: 0,
            maximumDistance: .infinity,
            pressing: { pressing in isPressed = pressing },
            perform: {}
        )
    }
}

// MARK: - Preview

struct ShowMoreButton_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            ShowMoreButton(title: "Show More") {}
            ShowMoreButton(title: "Загрузить ещё") {}
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .previewLayout(.sizeThatFits)
    }
}
