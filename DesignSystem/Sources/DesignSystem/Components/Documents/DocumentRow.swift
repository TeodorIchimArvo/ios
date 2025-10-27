//
//  DocumentRow.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 19.10.2025.
//

import SwiftUI

// MARK: - Document Row
public struct DocumentRow: View {
    // MARK: - Properties
    let icon: Image
    let title: String
    let subtitle: String?
    let action: () -> Void
    
    // MARK: - Initialization
    public init(
        icon: Image,
        title: String,
        subtitle: String? = nil,
        action: @escaping () -> Void = {}
    ) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.action = action
    }
    
    // MARK: - Body
    public var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                // Icon
                icon
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: 24, height: 24)
                    .foregroundStyle(Color(.primaryOrange))
                
                // Text content
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(Color(.darkGray))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.system(size: 14))
                            .foregroundStyle(Color.gray)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .lineLimit(2)
                    }
                }
                
                // Arrow
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.gray)
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(.filterBorderGray), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 12) {
        DocumentRow(
            icon: Image(systemName: "doc.fill"),
            title: "Ownership documents",
            subtitle: "The ownership documents of the property before it is sold and transferred to our SPV."
        ) {
            print("Tapped")
        }
        
        DocumentRow(
            icon: Image(systemName: "doc.text.fill"),
            title: "Valuation Report",
            subtitle: "Professional valuation report from certified valuators"
        ) {
            print("Tapped")
        }
    }
    .padding()
}

