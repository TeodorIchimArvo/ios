//
//  AnimatedLoader.swift
//  DesignSystem
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI

// MARK: - Animated Loader Component
public struct AnimatedLoader: View {
    @State private var currentFrame: Int = 0
    @State private var animationTimer: Timer?
    
    private let frameDuration: Double
    private let size: CGFloat
    private let color: Color
    
    // Animation sequence: loader-1, loader-3, loader-5, loader-9, loader-5, loader-3, loader-1
    private let animationSequence: [Image] = [
        .loader1,
        .loader3,
        .loader5,
        .loader9,
        .loader5,
        .loader3,
        .loader1
    ]
    
    public init(
        frameDuration: Double = 0.15,
        size: CGFloat = 40,
        color: Color = .primaryOrange
    ) {
        self.frameDuration = frameDuration
        self.size = size
        self.color = color
    }
    
    public var body: some View {
        animationSequence[currentFrame]
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(width: size, height: size)
            .foregroundColor(color)
            .onAppear {
                startAnimation()
            }
            .onDisappear {
                stopAnimation()
            }
    }
    
    private func startAnimation() {
        animationTimer = Timer.scheduledTimer(withTimeInterval: frameDuration, repeats: true) { _ in
            withAnimation(.easeInOut(duration: frameDuration)) {
                currentFrame = (currentFrame + 1) % animationSequence.count
            }
        }
    }
    
    private func stopAnimation() {
        animationTimer?.invalidate()
        animationTimer = nil
    }
}

// MARK: - Preview
struct AnimatedLoader_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 30) {
            // Default loader
            AnimatedLoader()
            
            // Large loader
            AnimatedLoader(size: 60)
            
            // Custom color loader
            AnimatedLoader(color: .blue)
            
            // Fast animation
            AnimatedLoader(frameDuration: 0.1)
            
            // Slow animation
            AnimatedLoader(frameDuration: 0.3)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .previewLayout(.sizeThatFits)
    }
}
