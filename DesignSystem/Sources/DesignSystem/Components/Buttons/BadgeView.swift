//
//  BadgeView.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 05.09.2025.
//

import SwiftUI

public enum BadgeType {
    case capitalAppreciation
    case highYield
    case balanced
    case new
}

public struct BadgeView: View {
    let type: BadgeType

    public init(type: BadgeType) {
        self.type = type
    }

    public var body: some View {
        HStack(spacing: 6) {
            Image(iconResource)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 12, height: 12)
                .foregroundStyle(primaryColor)

            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(primaryColor)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(backgroundColor)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(primaryColor, lineWidth: 0.5)
        )
    }

    private var title: String {
        switch type {
        case .capitalAppreciation:
            return "Capital Appreciation"
        case .highYield:
            return "High Yield"
        case .balanced:
            return "Balanced"
        case .new:
            return "New"
        }
    }

    private var iconResource: ImageResource {
        switch type {
        case .capitalAppreciation:
            return .plantFill
        case .highYield:
            return .twoCoins
        case .balanced:
            return .mingcuteBalance
        case .new:
            return .sparkles
        }
    }

    private var primaryColor: Color {
        switch type {
        case .capitalAppreciation:
            return Color(.filterGreen)
        case .highYield:
            return Color(.filterTeal)
        case .balanced:
            return Color(.filterBrown)
        case .new:
            return Color(.buttonDarkGray)
        }
    }

    private var backgroundColor: Color {
        return .white
    }
}

// MARK: - Preview
struct BadgeView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 8) {
            BadgeView(type: .capitalAppreciation)
            BadgeView(type: .highYield)
            BadgeView(type: .balanced)
            BadgeView(type: .new)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .previewLayout(.sizeThatFits)
    }
}
