//
//  VerificationCodeInput.swift
//  DesignSystem
//
//  Created by Konrad on 01.09.2025.
//

import SwiftUI

// MARK: - Verification Code Component
public struct VerificationCodeInput: View {
    @Binding private var code: String
    @FocusState private var isFocused: Bool
    @State private var cursorPosition: Int = 0
    
    private let numberOfFields: Int
    private let onCodeChange: ((String) -> Void)?
    
    public init(
        code: Binding<String>,
        numberOfFields: Int = 6,
        onCodeChange: ((String) -> Void)? = nil
    ) {
        self._code = code
        self.numberOfFields = numberOfFields
        self.onCodeChange = onCodeChange
    }
    
    public var body: some View {
        GeometryReader { geometry in
            let availableWidth = geometry.size.width
            let spacing: CGFloat = 8
            let totalSpacing = spacing * CGFloat(numberOfFields - 1)
            let fieldWidth = (availableWidth - totalSpacing) / CGFloat(numberOfFields)
            let fieldSize = min(fieldWidth, 60) // Max 60pt to prevent fields from being too large
            
            HStack(spacing: spacing) {
                ForEach(0..<numberOfFields, id: \.self) { index in
                    codeDigitView(for: index, size: fieldSize)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .frame(height: 60) // Fixed height to maintain square aspect ratio
        .background(
            TextField("", text: $code)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .focused($isFocused)
                .opacity(0)
                .onChange(of: code) { _, newValue in
                    if newValue.count > numberOfFields {
                        code = String(newValue.prefix(numberOfFields))
                    }
                    cursorPosition = min(code.count, numberOfFields)
                    onCodeChange?(code)
                    if code.count == numberOfFields {
                        isFocused = false
                    }
                }
        )
        .onAppear {
            cursorPosition = min(code.count, numberOfFields)
        }
        .onChange(of: code) { _, _ in
            cursorPosition = min(code.count, numberOfFields)
        }
    }
    
    private func codeDigitView(for index: Int, size: CGFloat) -> some View {
        let digit = index < code.count ? String(code[code.index(code.startIndex, offsetBy: index)]) : ""
        let isCurrentDigit = index == cursorPosition && isFocused
        
        return ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(digitBorderColor(for: index), lineWidth: digitBorderWidth(for: index))
                )
                .frame(width: size, height: size)
            
            Text(digit)
                .font(.blinkerSemiBold(size: size * 0.5)) // Font size scales with field size
                .foregroundStyle(.black)
            
            if isCurrentDigit {
                Rectangle()
                    .fill(Color(.primaryOrange))
                    .frame(width: 2, height: size * 0.5) // Cursor height scales with field size
                    .opacity(1)
                    .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: isCurrentDigit)
            }
        }
        .onTapGesture {
            cursorPosition = min(code.count, numberOfFields)
            isFocused = true
        }
    }
    
    private func digitBorderColor(for index: Int) -> Color {
        return Color.filterBorderGray
    }
    
    private func digitBorderWidth(for index: Int) -> CGFloat {
        let isCurrentDigit = index == cursorPosition && isFocused
        if isCurrentDigit {
            return 1.5
        } else {
            return 1
        }
    }
}
