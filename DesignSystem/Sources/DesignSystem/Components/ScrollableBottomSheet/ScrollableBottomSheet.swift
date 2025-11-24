//
//  ScrollableBottomSheet.swift
//  DesignSystem
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import UIKit

// MARK: - Scrollable Bottom Sheet
public struct ScrollableBottomSheet<Content: View, Background: View>: View {
    // MARK: - Properties
    @Binding private var isExpanded: Bool
    private let collapsedHeight: CGFloat
    private let expandedHeight: CGFloat
    private let backgroundColor: Color
    private let content: Content
    private let background: Background?
    private let includeTabBarHeight: Bool
    private let dragActivationHeight: CGFloat = 120
    
    // MARK: - State
    @State private var dragOffset: CGFloat = 0
    
    // MARK: - Initialization
    public init(
        isExpanded: Binding<Bool>,
        collapsedHeight: CGFloat = 200,
        expandedHeight: CGFloat = 0.7,
        backgroundColor: Color = .white,
        includeTabBarHeight: Bool = false,
        background: Background? = nil,
        @ViewBuilder content: () -> Content
    ) where Background == EmptyView {
        self._isExpanded = isExpanded
        self.collapsedHeight = collapsedHeight
        self.expandedHeight = expandedHeight
        self.backgroundColor = backgroundColor
        self.includeTabBarHeight = includeTabBarHeight
        self.background = nil
        self.content = content()
    }
    
    public init(
        isExpanded: Binding<Bool>,
        collapsedHeight: CGFloat = 200,
        expandedHeight: CGFloat = 0.7,
        backgroundColor: Color = .white,
        includeTabBarHeight: Bool = false,
        @ViewBuilder background: () -> Background,
        @ViewBuilder content: () -> Content
    ) {
        self._isExpanded = isExpanded
        self.collapsedHeight = collapsedHeight
        self.expandedHeight = expandedHeight
        self.backgroundColor = backgroundColor
        self.includeTabBarHeight = includeTabBarHeight
        self.background = background()
        self.content = content()
    }
    
    // MARK: - Body
    public var body: some View {
        GeometryReader { geometry in
            let sheetExpandedHeight = expandedHeight(geometry: geometry)
            let visibleHeight = min(
                sheetExpandedHeight,
                max(collapsedHeight, currentHeight(geometry: geometry) - dragOffset)
            )
            let maxDragDistance = max(sheetExpandedHeight - collapsedHeight, 0)
            
            let dragGesture = DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let clampedTranslation = max(-maxDragDistance, min(maxDragDistance, value.translation.height))
                    dragOffset = clampedTranslation
                }
                .onEnded { value in
                    let threshold: CGFloat = 50
                    let velocity = value.predictedEndTranslation.height - value.translation.height
                    
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                        if value.translation.height < -threshold || velocity < -200 {
                            isExpanded = true
                        } else if value.translation.height > threshold || velocity > 200 {
                            isExpanded = false
                        }
                        dragOffset = 0
                    }
                }
            
            VStack(spacing: 0) {
                Spacer()
                
                ZStack(alignment: .top) {
                    // Background (if provided) - always full expanded height
                    if let background = background {
                        background
                            .frame(width: geometry.size.width, height: sheetExpandedHeight)
                            .clipped()
                    } else {
                        // Default background color
                        backgroundColor
                    }
                    
                    VStack(spacing: 0) {
                        // Drag Handle
                        dragHandle
                        
                        // Scrollable Content - always full expanded height, clipped by parent frame
                        ScrollViewReader { proxy in
                            ScrollView {
                                VStack(spacing: 0) {
                                    content
                                        .id("top")
                                }
                                .frame(
                                    maxWidth: .infinity,
                                    minHeight: max(sheetExpandedHeight - 60, 0),
                                    alignment: .top
                                )
                            }
                            .frame(height: max(sheetExpandedHeight - 60, 0)) // Keep content height constant
                            .onChange(of: isExpanded) { _, newValue in
                                // When collapsing, scroll to top instantly
                                if !newValue {
                                    proxy.scrollTo("top", anchor: .top)
                                }
                            }
                        }
                    }
                    .frame(width: geometry.size.width, height: sheetExpandedHeight, alignment: .top) // Content always renders at expanded height
                }
                .background(background == nil ? backgroundColor : Color.clear)
                .cornerRadius(20, corners: [.topLeft, .topRight])
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: -5)
                .frame(width: geometry.size.width, height: visibleHeight, alignment: .top)
                .clipped()
                .animation(nil, value: dragOffset)
                .overlay(alignment: .top) {
                    Color.clear
                        .frame(width: geometry.size.width,
                               height: isExpanded ? dragActivationHeight : visibleHeight)
                        .contentShape(Rectangle())
                        .gesture(dragGesture)
                }
            }
            .ignoresSafeArea(edges: includeTabBarHeight ? .bottom : []) // Ignore bottom safe area when including tab bar
        }
    }
    
    // MARK: - Computed Properties
    private func expandedHeight(geometry: GeometryProxy) -> CGFloat {
        if includeTabBarHeight {
            // When including tab bar, extend to bottom screen edge
            // GeometryReader size excludes safe area, so we add it back to extend over tab bar
            let fullAvailableHeight = geometry.size.height + geometry.safeAreaInsets.bottom
            if expandedHeight <= 1 {
                // Ratio: apply to full available height including safe area
                return fullAvailableHeight * expandedHeight
            } else {
                // Absolute value: add safe area to extend over tab bar
                return expandedHeight + geometry.safeAreaInsets.bottom
            }
        } else {
            // Default behavior: exclude tab bar
            if expandedHeight <= 1 {
                // Ratio: apply to height minus safe area bottom
                return (geometry.size.height - geometry.safeAreaInsets.bottom) * expandedHeight
            } else {
                // Absolute value: use as-is
                return expandedHeight
            }
        }
    }
    
    private func currentHeight(geometry: GeometryProxy) -> CGFloat {
        if isExpanded {
            // When expanded, use the full expanded height
            return expandedHeight(geometry: geometry)
        } else {
            // When collapsed, use the collapsed height
            return collapsedHeight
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
}
