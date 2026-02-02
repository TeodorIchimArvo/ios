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
    let action: () -> Void

    public init(
        title: String,
        iconName: String,
        isSelected: Bool,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.iconName = iconName
        self.isSelected = isSelected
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
            .foregroundColor(isSelected ? .white : .black)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.black : Color.white)
            .cornerRadius(20)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(FilterChipButtonStyle())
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
