//
//  DepositSuccessView.swift
//  Arvo
//
//  Created by Krzystof Kaczmarek on 03.11.2025.
//

import DesignSystem
import SwiftUI

struct DepositSuccessView: View {
    let depositedAmount: Double
    let newBalance: Double
    let onDismiss: () -> Void
    
    var body: some View {
        ZStack {
            // Semi-transparent background
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    // Optionally allow dismissing by tapping background
                }
            
            // Success Card
            VStack(spacing: 0) {
                Spacer()
                
                VStack(spacing: 0) {
                    // Success Badge Icon
                    successBadgeIcon
                        .padding(.vertical, 32)
                    
                    // Success Title
                    Text("Deposit successful")
                        .font(.blinkerSemiBold(size: 24))
                        .foregroundColor(.buttonDarkGray)
                        .padding(.bottom, 4)
                    
                    // Subtitle
                    HStack(spacing: 4) {
                        Image.dirhamSign
                            .renderingMode(.template)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 14, height: 14)
                            .foregroundColor(.sand2)
                        
                        Text(formatAmount(depositedAmount))
                            .font(.blinkerSemiBold(size: 18))
                            .foregroundColor(.sand2)
                        
                        Text("have been added to Arvo Wallet")
                            .font(.blinker(size: 18))
                            .foregroundColor(.sand2)
                    }
                    .padding(.bottom, 12)
                    
                    // Balance Section
                    VStack(spacing: 8) {
                        Text("Balance")
                            .font(.blinker(size: 14))
                            .foregroundColor(.sand2)
                        
                        CurrencyText.semiBold(value: newBalance, size: 24, color: .sand2)
                    }
                    .padding(.top, 8)
                    
                    // Explore Properties Button
                    PrimaryButton(
                        title: "Explore Properties",
                        style: .primary,
                        state: .normal,
                        iconName: "arrow_right",
                        widthMode: .fullWidth,
                        action: {
                        onDismiss()
                    })
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
                    .padding(.top, 16)
                }
                .background(Color.white)
                .cornerRadius(24)
                .padding(.horizontal, 24)
                
                Spacer()
            }
        }
    }
    
    // MARK: - Success Badge Icon
    private var successBadgeIcon: some View {
        ZStack {
            // Badge shape (starburst/seal shape)
            BadgeShape()
                .fill(Color(hex: "#E8F5E8"))
                .frame(width: 80, height: 80)
            
            BadgeShape()
                .stroke(Color(hex: "#6B8E6B"), lineWidth: 2)
                .frame(width: 80, height: 80)
            
            // Checkmark
            Image(systemName: "checkmark")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color(hex: "#6B8E6B"))
        }
    }
    
    // MARK: - Helper Methods
    private func formatAmount(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.usesGroupingSeparator = true
        formatter.maximumFractionDigits = value.truncatingRemainder(dividingBy: 1) == 0 ? 0 : 2
        return formatter.string(from: NSNumber(value: value)) ?? "\(Int(value))"
    }
}

// MARK: - Badge Shape (Starburst/Seal shape)
struct BadgeShape: Shape {
    let points: Int = 12
    let innerRadiusRatio: CGFloat = 0.85
    
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerRadius = min(rect.width, rect.height) / 2
        let innerRadius = outerRadius * innerRadiusRatio
        
        var path = Path()
        
        for i in 0..<(points * 2) {
            let angle = (CGFloat(i) * .pi / CGFloat(points)) - .pi / 2
            let radius = i.isMultiple(of: 2) ? outerRadius : innerRadius
            let point = CGPoint(
                x: center.x + radius * cos(angle),
                y: center.y + radius * sin(angle)
            )
            
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        
        path.closeSubpath()
        return path
    }
}

#Preview {
    DepositSuccessView(
        depositedAmount: 2000,
        newBalance: 2000,
        onDismiss: {}
    )
}
