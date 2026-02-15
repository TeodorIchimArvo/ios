//
//  LeafIcon.swift
//  DesignSystem
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI

// MARK: - Leaf Shape
struct LeafShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let scaleX = rect.width / 38.7656
        let scaleY = rect.height / 36.2422
        let r: CGFloat = 8 * min(scaleX, scaleY)

        // Start below top-left rounded corner
        path.move(to: CGPoint(x: 0, y: r))

        // Top-left rounded corner using arc
        path.addArc(
            center: CGPoint(x: r, y: r),
            radius: r,
            startAngle: .degrees(180),
            endAngle: .degrees(270),
            clockwise: false
        )

        // Top edge (flat)
        path.addLine(to: CGPoint(x: 38.2656 * scaleX, y: 0))

        // Top-right curved portion
        path.addCurve(
            to: CGPoint(x: 29.3516 * scaleX, y: 15.4697 * scaleY),
            control1: CGPoint(x: 32.9226 * scaleX, y: 3.00314 * scaleY),
            control2: CGPoint(x: 29.3516 * scaleX, y: 8.74948 * scaleY)
        )

        // Right and bottom curves (same as before)
        path.addCurve(
            to: CGPoint(x: 14.5771 * scaleX, y: 30.2451 * scaleY),
            control1: CGPoint(x: 29.3516 * scaleX, y: 23.6296 * scaleY),
            control2: CGPoint(x: 22.737 * scaleX, y: 30.2449 * scaleY)
        )
        path.addLine(to: CGPoint(x: 9.37012 * scaleX, y: 30.2451 * scaleY))
        path.addCurve(
            to: CGPoint(x: 0 * scaleX, y: 36.2422 * scaleY),
            control1: CGPoint(x: 6.74363 * scaleX, y: 30.2451 * scaleY),
            control2: CGPoint(x: 4.27169 * scaleX, y: 31.0382 * scaleY)
        )

        // Left edge (flat, back to top-left rounded corner)
        path.addLine(to: CGPoint(x: 0, y: r))
        path.closeSubpath()
        return path
    }
}

// MARK: - Leaf Icon Component
public struct LeafIcon: View {
    let iconName: String
    let color: Color
    let imageOffset: CGPoint
    
    public init(iconName: String, color: Color, imageOffset: CGPoint = CGPoint(x: 0, y: 0)) {
        self.iconName = iconName
        self.color = color
        self.imageOffset = imageOffset
    }
    
    public var body: some View {
        ZStack {
            // Background shape
            LeafShape()
                .fill(color)
            
            // Icon image with adjustable position
            Image(iconName, bundle: Bundle.module)
                .resizable()
                .frame(width: 16, height: 16)
                .foregroundStyle(.white)
                .offset(x: imageOffset.x, y: imageOffset.y)
        }
        .frame(width: 32, height: 32)
    }
}



