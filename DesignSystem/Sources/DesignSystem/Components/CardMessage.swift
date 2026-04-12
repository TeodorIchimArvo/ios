//
//  CardMessage.swift
//  DesignSystem
//

import SwiftUI

/// A component that displays a message card with either compact or standard variants.
///
/// ### Variants
/// - `compact`: Displays only the title and message in a minimal layout.
/// - `standard`: Includes space for an icon or illustration, suitable for more detailed information.
///
/// ```swift
/// CardMessage(title: "Notification", message: "Your investment is ready.", variant: .compact)
/// ```
public struct CardMessage: View {
    
    // MARK: - Types
    
    public enum Variant {
        case compact
        case standard
    }
    
    // MARK: - Properties
    
    private let title: String
    private let message: String
    private let icon: Image?
    private let variant: Variant
    
    // MARK: - Initialization
    
    public init(
        title: String,
        message: String,
        icon: Image? = nil,
        variant: Variant = .standard
    ) {
        self.title = title
        self.message = message
        self.icon = icon
        self.variant = variant
    }
    
    // MARK: - Body
    
    public var body: some View {
        VStack(alignment: .leading, spacing: variant == .compact ? 4 : 8) {
            headerView
            
            if variant == .standard {
                messageBody
            }
        }
        .padding(variant == .compact ? 12 : 16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.sand8, lineWidth: 1)
        )
    }
    
    // MARK: - Subviews
    
    private var headerView: some View {
        HStack(spacing: 10) {
            if let icon = icon {
                icon
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
            }
            
            Text(title)
                .font(.blinkerSemiBold(size: variant == .compact ? 14 : 16))
                .foregroundStyle(Color.textVeryDarkGray)
            
            Spacer()
        }
    }
    
    private var messageBody: some View {
        Text(message)
            .font(.blinker(size: 14))
            .foregroundStyle(Color.coolGray70)
            .fixedSize(horizontal: false, vertical: true)
    }
}

// MARK: - Preview

#Preview("Standard Card") {
    CardMessage(
        title: "Investment Update",
        message: "Your monthly dividend has been successfully processed and credited to your wallet.",
        icon: Image(systemName: "checkmark.circle.fill"),
        variant: .standard
    )
    .padding()
    .background(Color.uiBackground)
}

#Preview("Compact Card") {
    CardMessage(
        title: "Alert",
        message: "Check your documents.",
        variant: .compact
    )
    .padding()
    .background(Color.uiBackground)
}
