//
//  VerifiedStepView.swift
//  Arvo
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import DesignSystem

struct VerifiedStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel
    @State private var checkmarkScale: CGFloat = 0
    @State private var checkmarkOpacity: Double = 0
    
    var body: some View {
        VStack(spacing: 0) {}
            .onAppear {
                startSuccessAnimation()
            }
    }
    
    private func successDetail(icon: String, title: String, description: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .medium))
                .foregroundColor(.green)
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                Text(description)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.green.opacity(0.05))
        .cornerRadius(8)
    }
    
    private func startSuccessAnimation() {
        withAnimation(.easeOut(duration: 0.5).delay(0.2)) {
            checkmarkScale = 1.0
        }
        
        withAnimation(.easeOut(duration: 0.3).delay(0.2)) {
            checkmarkOpacity = 1.0
        }
    }
}
