//
//  FilterChip.swift
//  DesignSystem
//
//  Created by Konrad on 17.01.2026.
//

import SwiftUI

public struct FilterChip: View {
    let title: String
    let iconName: String
    let isSelected: Bool
    let isDisabled: Bool
    let color: Color
    let action: () -> Void

    public init(
        title: String,
        iconName: String,
        isSelected: Bool,
        isDisabled: Bool = false,
        color: Color = .black,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.iconName = iconName
        self.isSelected = isSelected
        self.isDisabled = isDisabled
        self.color = color
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(iconName, bundle: Bundle.module)
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: 16, height: 16)
                Text(title)
                    .font(.blinkerSemiBold(size: 12))
            }
            .foregroundColor(foregroundColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(backgroundColor)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(borderColor, lineWidth: borderWidth)
            )
            .opacity(isDisabled ? 0.4 : 1)
        }
        .disabled(isDisabled)
        .buttonStyle(FilterChipButtonStyle())
    }

    private var foregroundColor: Color {
        if isDisabled { return Color.gray.opacity(0.6) }
        return isSelected ? .white : .black
    }

    private var backgroundColor: Color {
        if isDisabled { return Color.gray.opacity(0.15) }
        return isSelected ? color : .white
    }

    private var borderColor: Color {
        if isDisabled { return Color.gray.opacity(0.15) }
        return isSelected ? color : Color.gray.opacity(0.3)
    }

    private var borderWidth: CGFloat {
        isSelected ? 0 : 1
    }
}

// Custom button style to ensure proper touch handling
struct FilterChipButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.7 : 1.0)
    }
}

#Preview {
    HStack {
        FilterChip(title: "High Growth", iconName: "plant_fill", isSelected: true) {}
        FilterChip(title: "Balanced", iconName: "mingcute_balance", isSelected: false) {}
        FilterChip(title: "High Yield", iconName: "two_coins", isSelected: false) {}
    }
    .padding()
}
