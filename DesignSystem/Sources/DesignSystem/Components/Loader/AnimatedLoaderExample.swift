//
//  AnimatedLoaderExample.swift
//  DesignSystem
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI

struct AnimatedLoaderExample: View {
    var body: some View {
        VStack(spacing: 40) {
            Text("Animated Loader Examples")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            VStack(spacing: 30) {
                // Default loader
                VStack(spacing: 8) {
                    Text("Default Loader")
                        .font(.headline)
                    AnimatedLoader()
                }
                
                // Large loader
                VStack(spacing: 8) {
                    Text("Large Loader")
                        .font(.headline)
                    AnimatedLoader(size: 60)
                }
                
                // Custom color loader
                VStack(spacing: 8) {
                    Text("Blue Loader")
                        .font(.headline)
                    AnimatedLoader(color: .blue)
                }
                
                // Fast animation
                VStack(spacing: 8) {
                    Text("Fast Animation")
                        .font(.headline)
                    AnimatedLoader(frameDuration: 0.1)
                }
                
                // Slow animation
                VStack(spacing: 8) {
                    Text("Slow Animation")
                        .font(.headline)
                    AnimatedLoader(frameDuration: 0.3)
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color.gray.opacity(0.1))
    }
}

struct AnimatedLoaderExample_Previews: PreviewProvider {
    static var previews: some View {
        AnimatedLoaderExample()
    }
}
