//
//  ExpandableCard.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 19.10.2025.
//

import SwiftUI

// MARK: - Expandable Card
public struct ExpandableCard<Content: View>: View {
    // MARK: - Properties
    let title: String
    let icon: Image?
    @Binding var isExpanded: Bool
    let content: () -> Content
    
    // MARK: - Initialization
    public init(
        title: String,
        icon: Image? = nil,
        isExpanded: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.title = title
        self.icon = icon
        self._isExpanded = isExpanded
        self.content = content
    }
    
    // MARK: - Body
    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            Button(action: {
                withAnimation(.easeInOut(duration: 0.3)) {
                    isExpanded.toggle()
                }
            }) {
                HStack(spacing: 12) {
                    if let icon = icon {
                        icon
                            .resizable()
                            .renderingMode(.template)
                            .frame(width: 20, height: 20)
                            .foregroundStyle(Color(.darkGray))
                    }
                    
                    Text(title)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color(.darkGray))
                    
                    Spacer()
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color(.darkGray))
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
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
            
            // Content
            if isExpanded {
                VStack(spacing: 0) {
                    content()
                }
                .padding(.top, 16)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

// MARK: - Preview
#Preview {
    VStack(spacing: 20) {
        ExpandableCard(
            title: "What Investors Should Expect",
            icon: Image(systemName: "info.circle"),
            isExpanded: .constant(true)
        ) {
            VStack(spacing: 12) {
                Text("Content goes here")
                Text("More content")
                Text("Even more content")
            }
            .padding()
        }
        
        ExpandableCard(
            title: "Exit Strategy",
            isExpanded: .constant(false)
        ) {
            Text("Collapsed content")
        }
    }
    .padding()
}

