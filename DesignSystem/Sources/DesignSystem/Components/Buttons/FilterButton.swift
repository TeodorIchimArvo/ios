//
//  FilterButton.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 05.09.2025.
//

import SwiftUI

public enum FilterButtonType {
    case highYield
    case capitalAppreciation
    case balanced
    case clearAll
}

public enum FilterButtonState {
    case unselected
    case selected
    case selectedBordered
}

public struct FilterButton: View {
    let type: FilterButtonType
    let state: FilterButtonState
    let action: () -> Void

    @State private var isPressed = false

    public init(
        type: FilterButtonType,
        state: FilterButtonState = .unselected,
        action: @escaping () -> Void = {}
    ) {
        self.type = type
        self.state = state
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(iconResource)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 16, height: 16)
                    .foregroundColor(iconColor)

                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(textColor)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(backgroundColor)
            .cornerRadius(6)
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(borderColor, lineWidth: borderWidth)
            )
        }
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: isPressed)
        .onLongPressGesture(
            minimumDuration: 0, maximumDistance: .infinity,
            pressing: { pressing in
                isPressed = pressing
            }, perform: {})
    }

    private var title: String {
        switch type {
        case .highYield:
            return "High Yield"
        case .capitalAppreciation:
            return "Capital Appreciation"
        case .balanced:
            return "Balanced"
        case .clearAll:
            return "Clear All"
        }
    }

    private var iconResource: ImageResource {
        switch type {
        case .highYield:
            return .twoCoins
        case .capitalAppreciation:
            return .plantFill
        case .balanced:
            return .mingcuteBalance
        case .clearAll:
            return .close
        }
    }

    private var backgroundColor: Color {
        switch state {
        case .unselected:
            return .white.opacity(0.7)
        case .selected, .selectedBordered:
            return .white
        }
    }

    private var textColor: Color {
        switch (type, state) {
        case (.clearAll, _):
            return .black
        case (_, .unselected):
            return Color(.darkGray)
        case (_, .selected):
            return primaryColor
        case (_, .selectedBordered):
            return primaryColor
        }
    }

    private var iconColor: Color {
        return textColor
    }

    private var borderColor: Color {
        switch (type, state) {
        case (.clearAll, .unselected):
            return Color(.filterLightGray).opacity(0.8)
        case (.clearAll, _):
            return .clear
        case (_, .unselected):
            return .clear
        case (_, .selected):
            return primaryColor
        case (_, .selectedBordered):
            return primaryColor
        }
    }

    private var borderWidth: CGFloat {
        switch state {
        case .unselected:
            return 0
        case .selected:
            return 0.5
        case .selectedBordered:
            return 0.5
        }
    }

    private var primaryColor: Color {
        switch type {
        case .highYield:
            return Color(.filterTeal)
        case .capitalAppreciation:
            return Color(.filterGreen)
        case .balanced:
            return Color(.filterBrown)
        case .clearAll:
            return .black
        }
    }

    private var lightBackgroundColor: Color {
        switch type {
        case .highYield:
            return Color(.filterLightTeal)
        case .capitalAppreciation:
            return Color(.filterLightGreen)
        case .balanced:
            return Color(.filterLightBrown)
        case .clearAll:
            return Color(.filterLightGray)
        }
    }
}

// MARK: - Preview
struct FilterButton_Previews: PreviewProvider {
    static var previews: some View {
        HStack(spacing: 24) {
            // Not Active Column
            VStack(spacing: 12) {
                Text("Not Active")
                    .font(.headline)
                    .foregroundColor(.secondary)

                FilterButton(type: .highYield, state: .unselected)
                FilterButton(type: .capitalAppreciation, state: .unselected)
                FilterButton(type: .balanced, state: .unselected)
                FilterButton(type: .clearAll, state: .unselected)
            }

            // Active Column
            VStack(spacing: 12) {
                Text("Active")
                    .font(.headline)
                    .foregroundColor(.secondary)

                FilterButton(type: .highYield, state: .selected)
                FilterButton(type: .capitalAppreciation, state: .selected)
                FilterButton(type: .balanced, state: .selected)
                FilterButton(type: .clearAll, state: .selected)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .previewLayout(.sizeThatFits)
    }
}
