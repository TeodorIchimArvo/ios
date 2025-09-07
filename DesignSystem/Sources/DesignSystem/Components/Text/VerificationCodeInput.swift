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
        HStack(spacing: 8) {
            ForEach(0..<numberOfFields, id: \.self) { index in
                codeDigitView(for: index)
            }
        }
        .background(
            TextField("", text: $code)
                .keyboardType(.numberPad)
                .focused($isFocused)
                .opacity(0)
                .onChange(of: code) { _, newValue in
                    if newValue.count > numberOfFields {
                        code = String(newValue.prefix(numberOfFields))
                    }
                    cursorPosition = min(code.count, numberOfFields)
                    onCodeChange?(code)
                }
        )
        .onAppear {
            cursorPosition = min(code.count, numberOfFields)
        }
        .onChange(of: code) { _, _ in
            cursorPosition = min(code.count, numberOfFields)
        }
    }
    
    private func codeDigitView(for index: Int) -> some View {
        let digit = index < code.count ? String(code[code.index(code.startIndex, offsetBy: index)]) : ""
        let isCurrentDigit = index == cursorPosition && isFocused
        
        return ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(digitBorderColor(for: index), lineWidth: digitBorderWidth(for: index))
                )
                .frame(width: 48, height: 48)
            
            Text(digit)
                .font(.system(size: 24, weight: .medium))
                .foregroundStyle(.black)
            
            if isCurrentDigit {
                Rectangle()
                    .fill(Color(.primaryOrange))
                    .frame(width: 2, height: 24)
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
        return Color(.filterBorderGray)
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
