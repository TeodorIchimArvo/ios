//
//  VerificationBannerView.swift
//  Arvo
//
//  Created by Konrad on 02.11.2025.
//

import SwiftUI
import DesignSystem

struct VerificationBannerView: View {
    @Binding var isVisible: Bool
    let onGetVerifiedTapped: () -> Void
    
    @State private var dragOffset: CGFloat = 0
    @State private var isDragging: Bool = false
    
    private let dismissThreshold: CGFloat = 100 // Swipe down by 100 points to dismiss
    
    var body: some View {
        if isVisible {
            VStack(spacing: 0) {
                bannerContent
                    .offset(y: dragOffset)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                isDragging = true
                                // Only allow downward swipe
                                if value.translation.height > 0 {
                                    dragOffset = value.translation.height
                                }
                            }
                            .onEnded { value in
                                isDragging = false
                                
                                // Dismiss if swiped down past threshold
                                if value.translation.height > dismissThreshold {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                        dragOffset = 500 // Animate down off screen
                                    }
                                    
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                        isVisible = false
                                        dragOffset = 0
                                    }
                                } else {
                                    // Spring back to original position
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                        dragOffset = 0
                                    }
                                }
                            }
                    )
                    .animation(.spring(response: 0.3, dampingFraction: 0.8), value: dragOffset)
            }
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
    
    private var bannerContent: some View {
        VStack(spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                // Warning icon
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primaryOrange)

                // Text content
                VStack(alignment: .leading, spacing: 8) {
                    Text("Identification and Proof of Address required")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.black)
                        .multilineTextAlignment(.leading)
                    
                    Text("DFSA regulations require us to verify your passport and address before you can invest.")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.darkGray)
                        .multilineTextAlignment(.leading)
                }
                
                Spacer()
            }
            .padding(.top, 16)
            .padding(.horizontal, 16)
            
            // Get Verified button
            Button(action: {
                onGetVerifiedTapped()
            }) {
                Text("Get Verified")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color.white)
                    .cornerRadius(8)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.filterBorderGray, lineWidth: 1)
                    )
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .background(Color.white)
        .clipShape(
            .rect(
                topLeadingRadius: 16,
                bottomLeadingRadius: 16,
                bottomTrailingRadius: 16,
                topTrailingRadius: 16
            )
        )
        .padding(8)
        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: -5)
    }
}

// MARK: - Preview
struct VerificationBannerView_Previews: PreviewProvider {
    static var previews: some View {
        ZStack {
            Color.gray.opacity(0.3)
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                
                VerificationBannerView(
                    isVisible: .constant(true),
                    onGetVerifiedTapped: {
                        print("Get Verified tapped")
                    }
                )
            }
        }
    }
}

