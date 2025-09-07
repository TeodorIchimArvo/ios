//
//  CircledButton.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 05.09.2025.
//

import SwiftUI

public enum CircledButtonType {
    case share
    case star
    case bell
    case cart
    case close
    case more
}

public enum CircledButtonState {
    case normal
    case pressed
    case disabled
}

public struct CircledButton: View {
    let type: CircledButtonType
    let state: CircledButtonState
    let badgeCount: Int?
    let action: () -> Void
    
    @State private var isPressed = false
    
    public init(
        type: CircledButtonType,
        state: CircledButtonState = .normal,
        badgeCount: Int? = nil,
        action: @escaping () -> Void
    ) {
        self.type = type
        self.state = state
        self.badgeCount = badgeCount
        self.action = action
    }
    
    public var body: some View {
        Button(action: action) {
            ZStack {
                // Main button
                Circle()
                    .fill(backgroundColor)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Circle()
                            .stroke(borderColor, lineWidth: borderWidth)
                    )
                    .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                
                // Icon
                Image(iconResource)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 16, height: 16)
                    .foregroundStyle(iconColor)
                
                // Badge
                if let badgeCount = badgeCount, badgeCount > 0 {
                    ZStack {
                        Circle()
                            .fill(Color(.primaryOrange))
                            .frame(width: 18, height: 18)
                        
                        Text("\(badgeCount)")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .offset(x: 14, y: -14)
                }
            }
        }
        .disabled(state == .disabled)
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: isPressed)
        .onLongPressGesture(
            minimumDuration: 0, maximumDistance: .infinity,
            pressing: { pressing in
                if state != .disabled {
                    isPressed = pressing
                }
            }, perform: {})
    }
    
    private var iconResource: ImageResource {
        switch type {
        case .share: return .shareIcon
        case .star: return .star
        case .bell: return .bell
        case .cart: return .shoppingCart
        case .close: return .x
        case .more: return .moreVertical
        }
    }
    
    private var backgroundColor: Color {
        switch state {
        case .normal, .pressed:
            return .white
        case .disabled:
            return .white.opacity(0.5)
        }
    }
    
    private var iconColor: Color {
        switch state {
        case .normal:
            return Color(.buttonDarkGray)
        case .pressed:
            return Color(.buttonDarkGray).opacity(0.7)
        case .disabled:
            return Color(.buttonDarkGray).opacity(0.3)
        }
    }
    
    private var borderColor: Color {
        return .clear
    }
    
    private var borderWidth: CGFloat {
        return 0
    }
}

#Preview {
    VStack(spacing: 20) {
        Text("Circled Buttons")
            .font(.title2)
            .fontWeight(.bold)
        
        HStack(spacing: 16) {
            CircledButton(type: .share) { }
            
            CircledButton(type: .star) { }
            
            CircledButton(type: .bell, badgeCount: 9) { }
            
            CircledButton(type: .cart, badgeCount: 9) { }
            
            CircledButton(type: .close) { }
        }
        
        HStack(spacing: 16) {
            CircledButton(type: .more) { }
            
            CircledButton(type: .bell, state: .pressed) { }
            
            CircledButton(type: .cart, state: .disabled) { }
        }
    }
    .padding()
    .background(Color(.secondaryGray).opacity(0.1))
}
