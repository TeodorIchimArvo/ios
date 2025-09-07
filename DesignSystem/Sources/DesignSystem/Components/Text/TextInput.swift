//
//  TextInput.swift
//  DesignSystem
//
//  Created by Konrad on 01.09.2025.
//

import SwiftUI

// MARK: - Validation Type
public enum ValidationType {
    case email
    case phoneNumber
    case text
    case numbers
    case none
}

// MARK: - TextInput State
public enum TextInputState {
    case normal
    case focused
    case error
    case disabled
}

// MARK: - TextInput Component
public struct TextInput: View {
    // MARK: - Properties
    @Binding private var text: String
    @FocusState private var isFocused: Bool
    
    private let placeholder: String
    private let validationType: ValidationType
    private let errorMessage: String?
    private let characterLimit: Int?
    private let errorIcon: String
    private let onTextChange: ((String) -> Void)?
    
    // MARK: - Initializer
    public init(
        text: Binding<String>,
        placeholder: String,
        validationType: ValidationType = .none,
        errorMessage: String? = nil,
        characterLimit: Int? = nil,
        errorIcon: String = "exclamationmark.triangle.fill",
        onTextChange: ((String) -> Void)? = nil
    ) {
        self._text = text
        self.placeholder = placeholder
        self.validationType = validationType
        self.errorMessage = errorMessage
        self.characterLimit = characterLimit
        self.errorIcon = errorIcon
        self.onTextChange = onTextChange
    }
    
    // MARK: - Body
    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField(placeholder, text: $text)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(textColor)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(backgroundColor)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(borderColor, lineWidth: borderWidth)
                )
                .focused($isFocused)
                .onChange(of: text) { _, newValue in
                    let limitedText = applyCharacterLimit(newValue)
                    if limitedText != newValue {
                        text = limitedText
                    }
                    onTextChange?(limitedText)
                }
            
            if let errorMessage = errorMessage, !errorMessage.isEmpty {
                errorMessageView(errorMessage)
            }
        }
    }
    
    // MARK: - Error Message View
    private func errorMessageView(_ message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: errorIcon)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color(.primaryOrange))
            
            Text(message)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color(.primaryOrange))
            
            Spacer()
        }
    }
    
    // MARK: - Character Limit Helper
    private func applyCharacterLimit(_ text: String) -> String {
        guard let limit = characterLimit else { return text }
        return String(text.prefix(limit))
    }
    
    // MARK: - Computed Properties
    private var currentState: TextInputState {
        if let errorMessage = errorMessage, !errorMessage.isEmpty {
            return .error
        } else if isFocused {
            return .focused
        } else {
            return .normal
        }
    }
    
    private var backgroundColor: Color {
        switch currentState {
        case .normal, .focused:
            return .white
        case .error:
            return .white
        case .disabled:
            return Color(.secondaryGray)
        }
    }
    
    private var textColor: Color {
        switch currentState {
        case .normal, .focused:
            return .black
        case .error:
            return Color(.primaryOrange)
        case .disabled:
            return Color(.darkGray).opacity(0.6)
        }
    }
    
    private var borderColor: Color {
        switch currentState {
        case .normal:
            return Color(.filterBorderGray)
        case .focused:
            return Color(.primaryOrange)
        case .error:
            return Color(.primaryOrange)
        case .disabled:
            return Color(.filterBorderGray).opacity(0.5)
        }
    }
    
    private var borderWidth: CGFloat {
        switch currentState {
        case .normal, .disabled:
            return 1
        case .focused, .error:
            return 2
        }
    }
}

// MARK: - Validation Extension
extension TextInput {
    public static func validate(_ text: String, type: ValidationType) -> Bool {
        switch type {
        case .email:
            let emailRegex = "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
            return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: text)
        case .phoneNumber:
            let phoneRegex = "^[+]?[0-9]{10,15}$"
            return NSPredicate(format: "SELF MATCHES %@", phoneRegex).evaluate(with: text)
        case .text:
            return !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .numbers:
            let numberRegex = "^[0-9]+$"
            return NSPredicate(format: "SELF MATCHES %@", numberRegex).evaluate(with: text)
        case .none:
            return true
        }
    }
    
    public static func getErrorMessage(for type: ValidationType) -> String {
        switch type {
        case .email:
            return "Please enter a valid email address"
        case .phoneNumber:
            return "Please enter a valid phone number"
        case .text:
            return "This field is required"
        case .numbers:
            return "Please enter numbers only"
        case .none:
            return ""
        }
    }
}
