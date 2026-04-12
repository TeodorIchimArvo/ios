//
//  DocumentTile.swift
//  DesignSystem
//

import SwiftUI

/// A component that represents a single document item in the property details section.
/// It displays an icon, title, and description as per Figma design specifications.
///
/// ```swift
/// DocumentTile(title: "Investment Memo", description: "Detailed investment memo for this property.", fileType: .pdf) {
///     print("Tapped!")
/// }
/// ```
public struct DocumentTile: View {
    
    // MARK: - Types
    
    public enum FileType {
        case pdf
        case word
        case excel
        case other
        
        var iconName: String {
            switch self {
            case .pdf: return "doc.text.fill"
            case .word: return "doc.text"
            case .excel: return "tablecells.fill"
            case .other: return "doc.fill"
            }
        }
    }
    
    // MARK: - Properties
    
    private let title: String
    private let description: String?
    private let fileType: FileType
    private let action: () -> Void
    
    // MARK: - Initialization
    
    public init(
        title: String,
        description: String? = nil,
        fileType: FileType,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.description = description
        self.fileType = fileType
        self.action = action
    }
    
    // MARK: - Body
    
    public var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                iconView
                    .frame(width: 40, height: 40)
                    .background(Color.sand2.opacity(0.1)) // Light background for icon area
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.blinkerSemiBold(size: 16))
                        .foregroundStyle(Color.textVeryDarkGray)
                        .lineLimit(1)
                    
                    if let description = description {
                        Text(description)
                            .font(.blinker(size: 14))
                            .foregroundStyle(Color.coolGray70)
                            .lineLimit(2)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.blinker(size: 14))
                    .foregroundStyle(Color.textMediumGray)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .background(Color.cardFillMedium) // Using cardFillMedium from Color+DesignSystem
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.cardOutlineBright, lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    // MARK: - Subviews
    
    private var iconView: some View {
        Image(systemName: fileType.iconName)
            .resizable()
            .scaledToFit()
            .padding(8)
            .foregroundStyle(Color.sand7) 
    }
}

// MARK: - Preview
#Preview("Document Tile") {
    VStack(spacing: 16) {
        DocumentTile(title: "Investment Memo", description: "Detailed investment memo for this property.", fileType: .pdf) {}
        DocumentTile(title: "Title Deed", description: "Official ownership document.", fileType: .word) {}
        DocumentTile(title: "Valuation Report", description: "Professional valuation report from certified experts.", fileType: .excel) {}
    }
    .padding()
    .background(Color.uiBackground)
}
