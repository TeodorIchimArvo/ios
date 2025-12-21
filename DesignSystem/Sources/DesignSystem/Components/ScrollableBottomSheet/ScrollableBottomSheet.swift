//
//  ScrollableBottomSheet.swift
//  DesignSystem
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import UIKit

// MARK: - Gesture Coordinator
private struct GestureCoordinatorView: UIViewRepresentable {
    let onDragChanged: (CGFloat) -> Void
    let onDragEnded: (CGFloat, CGFloat) -> Void
    let dragActivationHeight: CGFloat
    let isExpanded: Bool
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .clear
        
        let panGesture = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePan(_:)))
        panGesture.delegate = context.coordinator
        view.addGestureRecognizer(panGesture)
        
        context.coordinator.panGesture = panGesture
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.onDragChanged = onDragChanged
        context.coordinator.onDragEnded = onDragEnded
        context.coordinator.isExpanded = isExpanded
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator: NSObject, UIGestureRecognizerDelegate {
        var panGesture: UIPanGestureRecognizer?
        var onDragChanged: ((CGFloat) -> Void)?
        var onDragEnded: ((CGFloat, CGFloat) -> Void)?
        var isExpanded: Bool = false
        private var startTranslation: CGFloat = 0
        
        @objc func handlePan(_ gesture: UIPanGestureRecognizer) {
            let translation = gesture.translation(in: gesture.view).y
            let velocity = gesture.velocity(in: gesture.view).y
            
            switch gesture.state {
            case .began:
                startTranslation = translation
                // Disable all ScrollView pan gestures in the view hierarchy
                disableScrollViews(in: gesture.view)
            case .changed:
                let delta = translation - startTranslation
                onDragChanged?(delta)
            case .ended, .cancelled:
                let finalTranslation = translation - startTranslation
                let finalVelocity = velocity
                onDragEnded?(finalTranslation, finalVelocity)
                // Re-enable ScrollView scrolling after a delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.enableScrollViews(in: gesture.view)
                }
            default:
                break
            }
        }
        
        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
            // Don't allow simultaneous recognition with ScrollView's pan gesture
            if otherGestureRecognizer is UIPanGestureRecognizer {
                // Check if it's a ScrollView's pan gesture
                if let scrollView = otherGestureRecognizer.view as? UIScrollView {
                    return false
                }
                // Check if it belongs to a ScrollView in the hierarchy
                if let scrollView = findScrollView(in: otherGestureRecognizer.view) {
                    return false
                }
            }
            return false
        }
        
        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRequireFailureOf otherGestureRecognizer: UIGestureRecognizer) -> Bool {
            // Our gesture should fail if it's a tap gesture (for buttons, etc.)
            return otherGestureRecognizer is UITapGestureRecognizer
        }
        
        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldBeRequiredToFailBy otherGestureRecognizer: UIGestureRecognizer) -> Bool {
            // ScrollView's pan gesture should require our gesture to fail when we're in the drag activation area
            if otherGestureRecognizer is UIPanGestureRecognizer {
                if let scrollView = otherGestureRecognizer.view as? UIScrollView {
                    return true
                }
                if findScrollView(in: otherGestureRecognizer.view) != nil {
                    return true
                }
            }
            return false
        }
        
        private func disableScrollViews(in view: UIView?) {
            guard let view = view else { return }
            var viewsToCheck = [view]
            while !viewsToCheck.isEmpty {
                let currentView = viewsToCheck.removeFirst()
                if let scrollView = currentView as? UIScrollView {
                    scrollView.isScrollEnabled = false
                }
                viewsToCheck.append(contentsOf: currentView.subviews)
            }
        }
        
        private func enableScrollViews(in view: UIView?) {
            guard let view = view else { return }
            var viewsToCheck = [view]
            while !viewsToCheck.isEmpty {
                let currentView = viewsToCheck.removeFirst()
                if let scrollView = currentView as? UIScrollView {
                    scrollView.isScrollEnabled = true
                }
                viewsToCheck.append(contentsOf: currentView.subviews)
            }
        }
        
        private func findScrollView(in view: UIView?) -> UIScrollView? {
            var currentView = view
            while let v = currentView {
                if let scrollView = v as? UIScrollView {
                    return scrollView
                }
                currentView = v.superview
            }
            return nil
        }
    }
}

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
    @State private var dragStartHeight: CGFloat = 0
    @State private var isDraggingSheet: Bool = false
    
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
            let sheetCollapsedHeight = collapsedHeight(geometry: geometry)
            let currentStateHeight = currentHeight(geometry: geometry)
            // During drag, use the height captured at drag start; otherwise use current state height
            let isDragging = abs(dragOffset) > 0.1 && isDraggingSheet
            let effectiveStartHeight = isDragging && dragStartHeight > 0 ? dragStartHeight : currentStateHeight
            let visibleHeight: CGFloat = isDragging
                ? min(
                    sheetExpandedHeight,
                    max(sheetCollapsedHeight, effectiveStartHeight - dragOffset)
                )  // Dragging - calculate purely from offset using captured start height
                : currentStateHeight  // Not dragging - use current state
            
            // Logging (only when dragging to avoid spam)
            let _ = isDragging ? {
                print("📏 [BottomSheet] Height calc - dragOffset: \(dragOffset), effectiveStartHeight: \(effectiveStartHeight), visibleHeight: \(visibleHeight), isExpanded: \(isExpanded), dragStartHeight: \(dragStartHeight)")
            }() : ()
            let maxDragDistance = max(sheetExpandedHeight - sheetCollapsedHeight, 0)
            
            // Handle drag using UIKit gesture coordinator
            let handleDragChanged: (CGFloat) -> Void = { translation in
                // Capture starting height on first drag movement
                if abs(dragOffset) < 0.1 && abs(translation) > 0.1 {
                    dragStartHeight = currentStateHeight
                    isDraggingSheet = true
                    print("🎯 [BottomSheet] Drag started - captured startHeight: \(dragStartHeight), isExpanded: \(isExpanded)")
                }
                // Only update drag offset during drag, don't change isExpanded
                let clampedTranslation = max(-maxDragDistance, min(maxDragDistance, translation))
                print("🔵 [BottomSheet] Drag changed - translation: \(translation), clamped: \(clampedTranslation), dragStartHeight: \(dragStartHeight), isExpanded: \(isExpanded)")
                dragOffset = clampedTranslation
            }
            
            let handleDragEnded: (CGFloat, CGFloat) -> Void = { finalTranslation, velocity in
                // Only determine expand/collapse on release
                let threshold: CGFloat = 50
                
                print("🟢 [BottomSheet] Drag ended - translation: \(finalTranslation), velocity: \(velocity), threshold: \(threshold)")
                print("🟢 [BottomSheet] Current state - isExpanded: \(isExpanded), dragStartHeight: \(dragStartHeight), collapsedHeight: \(sheetCollapsedHeight), expandedHeight: \(sheetExpandedHeight)")
                
                // Determine target state
                let shouldExpand = finalTranslation < -threshold || velocity < -200
                let shouldCollapse = finalTranslation > threshold || velocity > 200
                
                // Animate both state change and drag offset reset together
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    if shouldExpand {
                        print("✅ [BottomSheet] Expanding (translation: \(finalTranslation) < -\(threshold) OR velocity: \(velocity) < -200)")
                        isExpanded = true
                    } else if shouldCollapse {
                        print("✅ [BottomSheet] Collapsing (translation: \(finalTranslation) > \(threshold) OR velocity: \(velocity) > 200)")
                        isExpanded = false
                    } else {
                        print("⏸️ [BottomSheet] Returning to current position (translation: \(finalTranslation), velocity: \(velocity))")
                    }
                    // Reset drag offset as part of animation - sheet will smoothly transition from current drag position
                    dragOffset = 0
                }
                
                // Re-enable ScrollView and reset captured start height after animation completes
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    isDraggingSheet = false
                    dragStartHeight = 0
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
                            .scrollDisabled(isDraggingSheet) // Disable scrolling when dragging bottom sheet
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
                .overlay(alignment: .top) {
                    VStack(spacing: 0) {
                        // Drag activation area - hit testable for gestures
                        GestureCoordinatorView(
                            onDragChanged: handleDragChanged,
                            onDragEnded: handleDragEnded,
                            dragActivationHeight: dragActivationHeight,
                            isExpanded: isExpanded
                        )
                        .frame(width: geometry.size.width, height: dragActivationHeight)
                        
                        // Transparent spacer that doesn't intercept touches
                        // This allows content below to receive touches
                        Color.clear
                            .frame(width: geometry.size.width,
                                   height: max(0, (isExpanded ? dragActivationHeight : visibleHeight) - dragActivationHeight))
                            .allowsHitTesting(false)
                    }
                }
                .transaction { transaction in
                    if abs(dragOffset) > 0 {
                        transaction.animation = nil
                    }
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
    
    private func collapsedHeight(geometry: GeometryProxy) -> CGFloat {
        if includeTabBarHeight {
            // When including tab bar, use full available height
            let fullAvailableHeight = geometry.size.height + geometry.safeAreaInsets.bottom
            if collapsedHeight <= 1 {
                // Ratio: apply to full available height including safe area
                return fullAvailableHeight * collapsedHeight
            } else {
                // Absolute value: add safe area to extend over tab bar
                return collapsedHeight + geometry.safeAreaInsets.bottom
            }
        } else {
            // Default behavior: exclude tab bar
            if collapsedHeight <= 1 {
                // Ratio: apply to height minus safe area bottom
                return (geometry.size.height - geometry.safeAreaInsets.bottom) * collapsedHeight
            } else {
                // Absolute value: use as-is
                return collapsedHeight
            }
        }
    }
    
    private func currentHeight(geometry: GeometryProxy) -> CGFloat {
        if isExpanded {
            // When expanded, use the full expanded height
            return expandedHeight(geometry: geometry)
        } else {
            // When collapsed, use the collapsed height (may be ratio or absolute)
            return collapsedHeight(geometry: geometry)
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
