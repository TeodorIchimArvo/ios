//
//  ABTestDebugView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI

// MARK: - A/B Test Debug View
struct ABTestDebugView: View {
    @StateObject private var featureFlags = FeatureFlags.shared
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Current Assignment
                VStack(spacing: 8) {
                    Text("Current Map Provider")
                        .font(.headline)
                        .foregroundStyle(Color.darkGray)
                    
                    Text(featureFlags.selectedMapProvider.rawValue.capitalized)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(Color.primaryOrange)
                        .padding()
                        .background(Color.gray)
                        .cornerRadius(8)
                }
                
                // Manual Override Section
                VStack(spacing: 12) {
                    Text("Manual Override (Testing Only)")
                        .font(.headline)
                        .foregroundStyle(Color.darkGray)
                    
                    HStack(spacing: 12) {
                        Button("Google Maps") {
                            featureFlags.setMapProvider(.googleMaps)
                        }
                        .buttonStyle(DebugButtonStyle())
                        
                        Button("Apple Maps") {
                            featureFlags.setMapProvider(.appleMaps)
                        }
                        .buttonStyle(DebugButtonStyle())
                        
                        Button("Open Map Tiles") {
                            featureFlags.setMapProvider(.mapTiles)
                        }
                        .buttonStyle(DebugButtonStyle())
                    }
                }
                
                // Reset A/B Test
                VStack(spacing: 12) {
                    Text("A/B Test Controls")
                        .font(.headline)
                        .foregroundStyle(Color.darkGray)
                    
                    Button("Reset A/B Test") {
                        featureFlags.resetABTest()
                    }
                    .buttonStyle(ResetButtonStyle())
                }
                
                // Analytics Info
                VStack(spacing: 8) {
                    Text("Analytics")
                        .font(.headline)
                        .foregroundStyle(Color.darkGray)
                    
                    Text("Assignment: \(featureFlags.getCurrentAssignment())")
                        .font(.caption)
                        .foregroundStyle(Color.secondaryGray)
                        .padding()
                        .background(Color.gray)
                        .cornerRadius(6)
                }
                
                Spacer()
                
                // Instructions
                VStack(spacing: 8) {
                    Text("🧪 A/B Testing Instructions")
                        .font(.headline)
                        .foregroundStyle(Color.darkGray)
                    
                    Text("• Users are randomly assigned 50/50 to Google Maps or Apple Maps\n• Assignment is stored persistently\n• Use manual override for testing\n• Reset A/B test to reassign user")
                        .font(.caption)
                        .foregroundStyle(Color.secondaryGray)
                        .multilineTextAlignment(.leading)
                        .padding()
                        .background(Color.gray)
                        .cornerRadius(8)
                }
            }
            .padding()
            .navigationTitle("A/B Test Debug")
        }
    }
}

// MARK: - Debug Button Styles
struct DebugButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.primaryOrange)
            .cornerRadius(6)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

struct ResetButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.destructiveRed)
            .cornerRadius(6)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// MARK: - Preview
struct ABTestDebugView_Previews: PreviewProvider {
    static var previews: some View {
        ABTestDebugView()
    }
}
