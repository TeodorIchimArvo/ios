//
//  Slider.swift
//  DesignSystem
//
//  Created by Konrad on 01.09.2025.
//

import SwiftUI

// MARK: - Slider Style
public enum SliderStyle {
    case primary    // Green track with light green background
    case secondary  // Teal track with light teal background
    case neutral    // Gray track with light gray background
}

// MARK: - Slider Component
public struct Slider: View {
    @Binding private var value: Double
    @State private var isDragging: Bool = false
    
    private let question: String?
    private let valueFormatter: ((Double) -> String)?
    private let minValue: Double
    private let maxValue: Double
    private let step: Double
    private let style: SliderStyle
    private let onValueChanged: ((Double) -> Void)?
    
    public init(
        value: Binding<Double>,
        question: String? = nil,
        valueFormatter: ((Double) -> String)? = nil,
        minValue: Double,
        maxValue: Double,
        step: Double = 1.0,
        style: SliderStyle = .primary,
        onValueChanged: ((Double) -> Void)? = nil
    ) {
        self._value = value
        self.question = question
        self.valueFormatter = valueFormatter
        self.minValue = minValue
        self.maxValue = maxValue
        self.step = step
        self.style = style
        self.onValueChanged = onValueChanged
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Optional question text
            if let question = question {
                Text(question)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(Color(.darkGray))
            }
            
            // Optional formatted value display
            if let valueFormatter = valueFormatter {
                Text(valueFormatter(value))
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color(.darkGray))
            }
            
            // Slider track and thumb
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Track background
                    RoundedRectangle(cornerRadius: 4)
                        .fill(backgroundColor)
                        .frame(height: 8)
                    
                    // Track progress
                    RoundedRectangle(cornerRadius: 4)
                        .fill(progressColor)
                        .frame(width: progressWidth(in: geometry), height: 8)
                    
                    // Thumb
                    Circle()
                        .fill(Color.white)
                        .frame(width: 20, height: 20)
                        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                        .offset(x: thumbOffset(in: geometry))
                        .scaleEffect(isDragging ? 1.1 : 1.0)
                        .animation(.easeInOut(duration: 0.1), value: isDragging)
                }
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { gesture in
                            isDragging = true
                            let newValue = valueFromLocation(gesture.location.x, in: geometry)
                            let steppedValue = round(newValue / step) * step
                            let clampedValue = max(minValue, min(maxValue, steppedValue))
                            
                            if clampedValue != value {
                                value = clampedValue
                                onValueChanged?(clampedValue)
                            }
                        }
                        .onEnded { _ in
                            isDragging = false
                        }
                )
                .onTapGesture { location in
                    let newValue = valueFromLocation(location.x, in: geometry)
                    let steppedValue = round(newValue / step) * step
                    let clampedValue = max(minValue, min(maxValue, steppedValue))
                    
                    if clampedValue != value {
                        value = clampedValue
                        onValueChanged?(clampedValue)
                    }
                }
            }
            .frame(height: 20)
        }
    }
    
    private func progressWidth(in geometry: GeometryProxy) -> CGFloat {
        let progress = (value - minValue) / (maxValue - minValue)
        return geometry.size.width * progress
    }
    
    private func thumbOffset(in geometry: GeometryProxy) -> CGFloat {
        let progress = (value - minValue) / (maxValue - minValue)
        let maxOffset = geometry.size.width - 20 // Account for thumb width
        return progress * maxOffset
    }
    
    private func valueFromLocation(_ location: CGFloat, in geometry: GeometryProxy) -> Double {
        let progress = max(0, min(1, location / geometry.size.width))
        return minValue + progress * (maxValue - minValue)
    }
    
    private var backgroundColor: Color {
        switch style {
        case .primary:
            return Color(.filterLightGreen)
        case .secondary:
            return Color(.filterLightTeal)
        case .neutral:
            return Color(.filterLightGray)
        }
    }
    
    private var progressColor: Color {
        switch style {
        case .primary:
            return Color(.filterGreen)
        case .secondary:
            return Color(.filterTeal)
        case .neutral:
            return Color(.filterBorderGray)
        }
    }
}

// MARK: - Preview
struct Slider_Previews: PreviewProvider {
    @State static var investmentValue: Double = 10000
    @State static var volumeValue: Double = 50
    @State static var ratingValue: Double = 3
    
    static var previews: some View {
        VStack(spacing: 32) {
            // Investment slider with question and formatted value (matches screenshot)
            Slider(
                value: $investmentValue,
                question: "How much do you plan to invest per month?",
                valueFormatter: { value in
                    return "Up to AED \(Int(value).formatted())"
                },
                minValue: 1000,
                maxValue: 50000,
                step: 1000,
                style: .primary
            )
            
            // Simple slider with just formatted value
            Slider(
                value: $volumeValue,
                valueFormatter: { value in
                    return "Volume: \(Int(value))%"
                },
                minValue: 0,
                maxValue: 100,
                step: 1,
                style: .secondary
            )
            
            // Minimal slider without question or value display
            Slider(
                value: $ratingValue,
                minValue: 0,
                maxValue: 5,
                step: 0.1,
                style: .neutral
            )
            
            // Different styles
            VStack(spacing: 16) {
                Text("Different Styles")
                    .font(.headline)
                
                Slider(
                    value: $volumeValue,
                    minValue: 0,
                    maxValue: 100,
                    step: 1,
                    style: .primary
                )
                
                Slider(
                    value: $volumeValue,
                    minValue: 0,
                    maxValue: 100,
                    step: 1,
                    style: .secondary
                )
                
                Slider(
                    value: $volumeValue,
                    minValue: 0,
                    maxValue: 100,
                    step: 1,
                    style: .neutral
                )
            }
        }
        .padding()
        .background(Color(.secondaryGray))
        .previewLayout(.sizeThatFits)
    }
}
