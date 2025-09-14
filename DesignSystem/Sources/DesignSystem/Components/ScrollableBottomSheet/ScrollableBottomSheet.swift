//
//  ScrollableBottomSheet.swift
//  DesignSystem
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI

// MARK: - Scrollable Bottom Sheet
public struct ScrollableBottomSheet<Content: View>: View {
    // MARK: - Properties
    @Binding private var isExpanded: Bool
    private let collapsedHeight: CGFloat
    private let expandedHeight: CGFloat
    private let content: Content
    
    // MARK: - State
    @State private var dragOffset: CGFloat = 0
    @State private var isDragging: Bool = false
    
    // MARK: - Initialization
    public init(
        isExpanded: Binding<Bool>,
        collapsedHeight: CGFloat = 200,
        expandedHeight: CGFloat = 0.7,
        @ViewBuilder content: () -> Content
    ) {
        self._isExpanded = isExpanded
        self.collapsedHeight = collapsedHeight
        self.expandedHeight = expandedHeight
        self.content = content()
    }
    
    // MARK: - Body
    public var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                Spacer()
                
                VStack(spacing: 0) {
                    // Drag Handle
                    dragHandle
                    
                    // Scrollable Content
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 0) {
                                content
                                    .id("top")
                            }
                        }
                        .frame(maxHeight: expandedHeight(geometry: geometry) - 60) // Account for drag handle only
                        .scrollDisabled(!isExpanded) // Disable scrolling when collapsed
                        .simultaneousGesture(
                            DragGesture()
                                .onChanged { value in
                                    // Only interfere with bottom sheet drag when scrolling up from the very top
                                    if value.translation.height < 0 && value.startLocation.y < 100 {
                                        isDragging = true // Prevent bottom sheet drag when scrolling up from top
                                    } else {
                                        isDragging = false // Allow normal scrolling and bottom sheet drag
                                    }
                                }
                                .onEnded { _ in
                                    isDragging = false
                                }
                        )
                        .onChange(of: isExpanded) { _, newValue in
                            // When collapsing, scroll to top
                            if !newValue {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    proxy.scrollTo("top", anchor: .top)
                                }
                            }
                        }
                    }
                }
                .background(Color.white)
                .cornerRadius(20, corners: [.topLeft, .topRight])
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: -5)
                .frame(height: expandedHeight(geometry: geometry)) // Always use expanded height
                .offset(y: currentOffset(geometry: geometry) + dragOffset + 20) // Position based on state
                .gesture(dragGesture)
            }
        }
    }
    
    // MARK: - Computed Properties
    private func expandedHeight(geometry: GeometryProxy) -> CGFloat {
        if expandedHeight <= 1 {
            // When expanded, use the full screen height minus safe area bottom (tab bar)
            return geometry.size.height - geometry.safeAreaInsets.bottom
        } else {
            return expandedHeight
        }
    }
    
    private func currentOffset(geometry: GeometryProxy) -> CGFloat {
        if isExpanded {
            return 0 // Fully visible
        } else {
            // Hide the bottom sheet so only the collapsed height is visible
            let expandedHeightValue = expandedHeight(geometry: geometry)
            return expandedHeightValue - collapsedHeight
        }
    }
    
    // MARK: - Drag Handle
    private var dragHandle: some View {
        VStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2)
            .fill(Color.buttonDarkGray)
                .frame(width: 36, height: 4)
                .padding(.top, 8)
        }
        .padding(.bottom, 16)
        .onTapGesture {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                isExpanded.toggle()
            }
        }
    }
    
    
    // MARK: - Drag Gesture
    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                if !isDragging {
                    dragOffset = value.translation.height
                }
            }
            .onEnded { value in
                let threshold: CGFloat = 80 // Lower threshold for more responsive dragging
                let velocity = value.predictedEndTranslation.height - value.translation.height
                
                withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                    if value.translation.height < -threshold || velocity < -300 {
                        // Drag up - expand sheet (show more content)
                        isExpanded = true
                        dragOffset = 0
                    } else if value.translation.height > threshold || velocity > 300 {
                        // Drag down - collapse sheet (hide content under screen bounds)
                        isExpanded = false
                        dragOffset = 0
                    } else {
                        // Return to current position
                        dragOffset = 0
                    }
                }
            }
    }
}
