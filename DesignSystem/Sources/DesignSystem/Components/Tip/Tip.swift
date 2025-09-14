//
//  Tip.swift
//  DesignSystem
//
//  Created by Konrad on 01.09.2025.
//

import SwiftUI

// MARK: - Tip Component
public struct Tip: View {
    private let text: String
    private let backgroundColor: Color
    private let textColor: Color
    private let arrowDirection: ArrowDirection
    
    public enum ArrowDirection {
        case top
        case bottom
        case left
        case right
    }
    
    public init(
        text: String,
        backgroundColor: Color,
        textColor: Color,
        arrowDirection: ArrowDirection = .bottom
    ) {
        self.text = text
        self.backgroundColor = backgroundColor
        self.textColor = textColor
        self.arrowDirection = arrowDirection
    }
    
    public var body: some View {
        VStack(spacing: 0) {
            if arrowDirection == .bottom {
                tipContent
                arrowView
            } else if arrowDirection == .top {
                arrowView
                tipContent
            } else {
                HStack(spacing: 0) {
                    if arrowDirection == .right {
                        tipContent
                        arrowView
                    } else {
                        arrowView
                        tipContent
                    }
                }
            }
        }
    }
    
    private var tipContent: some View {
        Text(text)
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(textColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(backgroundColor)
            .cornerRadius(8)
    }
    
    private var arrowView: some View {
        switch arrowDirection {
        case .top:
            return AnyView(
                Triangle()
                    .fill(backgroundColor)
                    .frame(width: 12, height: 6)
            )
        case .bottom:
            return AnyView(
                Triangle()
                    .fill(backgroundColor)
                    .frame(width: 12, height: 6)
                    .rotationEffect(.degrees(180))
            )
        case .left:
            return AnyView(
                Triangle()
                    .fill(backgroundColor)
                    .frame(width: 6, height: 12)
                    .rotationEffect(.degrees(-90))
            )
        case .right:
            return AnyView(
                Triangle()
                    .fill(backgroundColor)
                    .frame(width: 6, height: 12)
                    .rotationEffect(.degrees(90))
            )
        }
    }
}

// MARK: - Triangle Shape
private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

// MARK: - Preview
struct Tip_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 40) {
            // Bottom arrow (default)
            VStack {
                Text("Button")
                    .padding()
                    .background(Color(.primaryOrange))
                    .foregroundColor(.white)
                    .cornerRadius(8)
                
                Tip(
                    text: "Available 1 Year after property funding",
                    backgroundColor: Color(.filterLightGray),
                    textColor: Color(.darkGray),
                    arrowDirection: .bottom
                )
            }
            
            // Top arrow
            VStack {
                Tip(
                    text: "This feature will be available soon",
                    backgroundColor: Color(.filterLightTeal),
                    textColor: Color(.filterTeal),
                    arrowDirection: .top
                )
                
                Text("Button")
                    .padding()
                    .background(Color(.primaryOrange))
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
            
            // Left arrow
            HStack {
                Tip(
                    text: "Coming in next update",
                    backgroundColor: Color(.filterLightBrown),
                    textColor: Color(.destructiveRed),
                    arrowDirection: .left
                )
                
                Text("Button")
                    .padding()
                    .background(Color(.primaryOrange))
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
            
            // Right arrow
            HStack {
                Text("Button")
                    .padding()
                    .background(Color(.primaryOrange))
                    .foregroundColor(.white)
                    .cornerRadius(8)
                
                Tip(
                    text: "Tooltip with right arrow",
                    backgroundColor: Color(.filterLightGreen),
                    textColor: Color(.filterGreen),
                    arrowDirection: .right
                )
            }
        }
        .padding()
        .background(Color(.secondaryGray))
        .previewLayout(.sizeThatFits)
    }
}
