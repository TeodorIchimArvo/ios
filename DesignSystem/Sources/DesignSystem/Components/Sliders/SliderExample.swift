//
//  SliderExample.swift
//  DesignSystem
//
//  Created by Konrad on 01.09.2025.
//

import SwiftUI

public struct SliderExample: View {
    // Investment slider states
    @State private var investmentValue: Double = 10000
    @State private var budgetValue: Double = 5000
    @State private var percentageValue: Double = 15
    
    // Volume and control states
    @State private var volumeValue: Double = 50
    @State private var temperatureValue: Double = 25
    @State private var ratingValue: Double = 3
    @State private var progressValue: Double = 75
    
    public init() {}
    
    public var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 32) {
                    // Investment Slider Examples (matches screenshot)
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Investment Sliders")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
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
                        
                        Slider(
                            value: $budgetValue,
                            question: "What's your monthly budget?",
                            valueFormatter: { value in
                                return "$\(Int(value).formatted())"
                            },
                            minValue: 500,
                            maxValue: 20000,
                            step: 500,
                            style: .secondary
                        )
                        
                        Slider(
                            value: $percentageValue,
                            question: "What percentage of your income?",
                            valueFormatter: { value in
                                return "\(Int(value))%"
                            },
                            minValue: 5,
                            maxValue: 50,
                            step: 5,
                            style: .neutral
                        )
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    
                    // Control Sliders with Value Display Only
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Control Sliders")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        Slider(
                            value: $volumeValue,
                            valueFormatter: { value in
                                return "Volume: \(Int(value))%"
                            },
                            minValue: 0,
                            maxValue: 100,
                            step: 1,
                            style: .primary
                        )
                        
                        Slider(
                            value: $temperatureValue,
                            valueFormatter: { value in
                                return "Temperature: \(Int(value))°C"
                            },
                            minValue: 10,
                            maxValue: 40,
                            step: 1,
                            style: .secondary
                        )
                        
                        Slider(
                            value: $ratingValue,
                            valueFormatter: { value in
                                return "Rating: \(String(format: "%.1f", value))/5.0"
                            },
                            minValue: 0,
                            maxValue: 5,
                            step: 0.1,
                            style: .neutral
                        )
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    
                    // Minimal Sliders (No Text)
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Minimal Sliders")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Progress Bar Style")
                                .font(.headline)
                                .foregroundStyle(.primary)
                            
                            Slider(
                                value: $progressValue,
                                minValue: 0,
                                maxValue: 100,
                                step: 1,
                                style: .primary
                            )
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Volume Control")
                                .font(.headline)
                                .foregroundStyle(.primary)
                            
                            Slider(
                                value: $volumeValue,
                                minValue: 0,
                                maxValue: 100,
                                step: 5,
                                style: .secondary
                            )
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Rating Input")
                                .font(.headline)
                                .foregroundStyle(.primary)
                            
                            Slider(
                                value: $ratingValue,
                                minValue: 0,
                                maxValue: 5,
                                step: 0.5,
                                style: .neutral
                            )
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    
                    // Style Variations
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Style Variations")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.primary)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Primary Style (Green)")
                                .font(.headline)
                                .foregroundStyle(.primary)
                            
                            Slider(
                                value: $volumeValue,
                                minValue: 0,
                                maxValue: 100,
                                step: 1,
                                style: .primary
                            )
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Secondary Style (Teal)")
                                .font(.headline)
                                .foregroundStyle(.primary)
                            
                            Slider(
                                value: $volumeValue,
                                minValue: 0,
                                maxValue: 100,
                                step: 1,
                                style: .secondary
                            )
                        }
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Neutral Style (Gray)")
                                .font(.headline)
                                .foregroundStyle(.primary)
                            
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
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                }
                .padding()
            }
            .background(Color(.secondaryGray))
            .navigationTitle("Slider Examples")
        }
    }
}

// MARK: - Preview
struct SliderExample_Previews: PreviewProvider {
    static var previews: some View {
        SliderExample()
    }
}
