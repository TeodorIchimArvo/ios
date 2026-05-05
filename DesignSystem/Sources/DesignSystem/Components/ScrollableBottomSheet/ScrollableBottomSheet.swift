//
//  ScrollableBottomSheet.swift
//  DesignSystem
//
//  Created by Konrad on 15.01.2025.
//

import SwiftUI
import UIKit

// MARK: - Sheet Scroll View (UIKit-backed unified scroll + sheet drag)
private struct SheetScrollView<Content: View>: UIViewControllerRepresentable {
    let content: Content
    let contentHeight: CGFloat
    @Binding var isExpanded: Bool
    let onDragChanged: (CGFloat) -> Void
    let onDragEnded: (CGFloat, CGFloat) -> Void
    let scrollToTopTrigger: Bool

    func makeUIViewController(context: Context) -> SheetScrollViewController {
        let vc = SheetScrollViewController()
        let coordinator = context.coordinator
        vc.scrollView.delegate = coordinator
        coordinator.scrollView = vc.scrollView
        coordinator.isExpanded = isExpanded
        coordinator.onDragChanged = onDragChanged
        coordinator.onDragEnded = onDragEnded

        let hostingController = UIHostingController(rootView: content)
        hostingController.view.backgroundColor = .clear
        hostingController.safeAreaRegions = []
        hostingController.sizingOptions = .intrinsicContentSize
        vc.setHostedContent(hostingController, minHeight: contentHeight)

        coordinator.hostingController = hostingController
        return vc
    }

    func updateUIViewController(_ vc: SheetScrollViewController, context: Context) {
        let coordinator = context.coordinator
        coordinator.isExpanded = isExpanded
        coordinator.onDragChanged = onDragChanged
        coordinator.onDragEnded = onDragEnded

        // Update hosted SwiftUI content
        coordinator.hostingController?.rootView = content

        // Update minimum height constraint if needed
        vc.updateMinHeight(contentHeight)

        // Scroll to top when trigger changes (sheet collapsing)
        if scrollToTopTrigger != coordinator.lastScrollToTopTrigger {
            coordinator.lastScrollToTopTrigger = scrollToTopTrigger
            vc.scrollView.setContentOffset(.zero, animated: false)
        }

        // When transitioning to collapsed, reset scroll position
        if !isExpanded && !coordinator.isTrackingSheet {
            vc.scrollView.setContentOffset(.zero, animated: false)
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    class Coordinator: NSObject, UIScrollViewDelegate {
        weak var scrollView: UIScrollView?
        var hostingController: UIHostingController<Content>?
        var isExpanded: Bool = false
        var onDragChanged: ((CGFloat) -> Void)?
        var onDragEnded: ((CGFloat, CGFloat) -> Void)?
        var lastScrollToTopTrigger: Bool = false

        // State tracking
        var isTrackingSheet: Bool = false
        private var sheetDragAccumulator: CGFloat = 0
        private var lastContentOffset: CGFloat = 0
        private var isDragging: Bool = false

        func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
            isDragging = true
            lastContentOffset = scrollView.contentOffset.y
            sheetDragAccumulator = 0
        }

        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            guard isDragging else { return }

            let offsetY = scrollView.contentOffset.y

            if !isExpanded {
                // Sheet is collapsed: intercept upward scroll to expand sheet
                if offsetY > 0 {
                    // User is scrolling up (content wants to move up) — drive sheet expansion
                    if !isTrackingSheet {
                        isTrackingSheet = true
                        sheetDragAccumulator = 0
                    }
                    let delta = offsetY - 0
                    sheetDragAccumulator += delta
                    scrollView.contentOffset.y = 0
                    // Negative translation = expand (drag upward)
                    onDragChanged?(-sheetDragAccumulator)
                } else if offsetY < 0 {
                    // User is pulling down while collapsed — also drive sheet (rubber band at collapsed)
                    if !isTrackingSheet {
                        isTrackingSheet = true
                        sheetDragAccumulator = 0
                    }
                    let delta = offsetY - 0
                    sheetDragAccumulator += delta
                    scrollView.contentOffset.y = 0
                    onDragChanged?(-sheetDragAccumulator)
                }
            } else {
                // Sheet is expanded
                if offsetY < 0 {
                    // User is pulling down past the top — drive sheet collapse
                    if !isTrackingSheet {
                        isTrackingSheet = true
                        sheetDragAccumulator = 0
                    }
                    let delta = offsetY - 0
                    sheetDragAccumulator += delta
                    scrollView.contentOffset.y = 0
                    // Positive translation = collapse (drag downward)
                    onDragChanged?(-sheetDragAccumulator)
                } else if isTrackingSheet {
                    // Was tracking sheet but now offset is positive — user reversed direction
                    // Keep tracking sheet drag
                    let delta = offsetY - 0
                    sheetDragAccumulator += delta
                    scrollView.contentOffset.y = 0
                    onDragChanged?(-sheetDragAccumulator)
                }
                // else: normal content scrolling, don't interfere
            }

            lastContentOffset = scrollView.contentOffset.y
        }

        func scrollViewWillEndDragging(
            _ scrollView: UIScrollView,
            withVelocity velocity: CGPoint,
            targetContentOffset: UnsafeMutablePointer<CGPoint>
        ) {
            if isTrackingSheet {
                // Stop any scroll deceleration — we're controlling sheet height
                targetContentOffset.pointee = scrollView.contentOffset
                let finalTranslation = -sheetDragAccumulator
                // velocity.y is in pt/s; negative = upward scroll
                let finalVelocity = -velocity.y * 1000
                onDragEnded?(finalTranslation, finalVelocity)
                isTrackingSheet = false
                sheetDragAccumulator = 0
                isDragging = false
            }
        }

        func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
            if isTrackingSheet {
                // Fallback in case willEndDragging didn't fire with our tracking
                let finalTranslation = -sheetDragAccumulator
                onDragEnded?(finalTranslation, 0)
                isTrackingSheet = false
                sheetDragAccumulator = 0
            }
            isDragging = false
        }

        func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
            isDragging = false
        }
    }
}

// MARK: - Sheet Scroll View Controller
private class SheetScrollViewController: UIViewController {
    let scrollView = UIScrollView()
    private var minHeightConstraint: NSLayoutConstraint?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        scrollView.backgroundColor = .clear
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = true
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never

        view.addSubview(scrollView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }

    func setHostedContent(_ controller: UIViewController, minHeight: CGFloat) {
        addChild(controller)
        scrollView.addSubview(controller.view)
        controller.didMove(toParent: self)

        controller.view.translatesAutoresizingMaskIntoConstraints = false
        let minH = controller.view.heightAnchor.constraint(greaterThanOrEqualToConstant: minHeight)
        minHeightConstraint = minH
        NSLayoutConstraint.activate([
            // Pin to content layout guide — drives contentSize automatically
            controller.view.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            controller.view.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            controller.view.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            controller.view.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            // Match width to scroll view frame
            controller.view.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            // Minimum height so content fills the visible area
            minH,
        ])
    }

    func updateMinHeight(_ height: CGFloat) {
        guard let constraint = minHeightConstraint, abs(constraint.constant - height) > 1 else { return }
        constraint.constant = height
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

    // MARK: - State
    @State private var dragOffset: CGFloat = 0
    @State private var dragStartHeight: CGFloat = 0
    @State private var isDraggingSheet: Bool = false
    @State private var scrollToTopTrigger: Bool = false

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
                )
                : currentStateHeight
            let maxDragDistance = max(sheetExpandedHeight - sheetCollapsedHeight, 0)

            // Handle drag using UIKit scroll view coordination
            let handleDragChanged: (CGFloat) -> Void = { translation in
                if abs(dragOffset) < 0.1 && abs(translation) > 0.1 {
                    dragStartHeight = currentStateHeight
                    isDraggingSheet = true
                }
                let clampedTranslation = max(-maxDragDistance, min(maxDragDistance, translation))
                dragOffset = clampedTranslation
            }

            let handleDragEnded: (CGFloat, CGFloat) -> Void = { finalTranslation, velocity in
                let threshold: CGFloat = 50

                let shouldExpand = finalTranslation < -threshold || velocity < -200
                let shouldCollapse = finalTranslation > threshold || velocity > 200

                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    if shouldExpand {
                        isExpanded = true
                    } else if shouldCollapse {
                        isExpanded = false
                        scrollToTopTrigger.toggle()
                    }
                    dragOffset = 0
                }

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
                        backgroundColor
                    }

                    VStack(spacing: 0) {
                        // Drag Handle (visual + tap to toggle + drag to resize)
                        dragHandle
                            .gesture(
                                DragGesture(minimumDistance: 5, coordinateSpace: .global)
                                    .onChanged { value in
                                        handleDragChanged(value.translation.height)
                                    }
                                    .onEnded { value in
                                        handleDragEnded(value.translation.height, value.velocity.height)
                                    }
                            )

                        // Unified scroll view that coordinates content scroll + sheet drag
                        SheetScrollView(
                            content: content,
                            contentHeight: max(sheetExpandedHeight - 60, 0),
                            isExpanded: $isExpanded,
                            onDragChanged: handleDragChanged,
                            onDragEnded: handleDragEnded,
                            scrollToTopTrigger: scrollToTopTrigger
                        )
                        .frame(height: max(sheetExpandedHeight - 60, 0))
                    }
                    .frame(width: geometry.size.width, height: sheetExpandedHeight, alignment: .top)
                }
                .background(background == nil ? backgroundColor : Color.clear)
                .cornerRadius(20, corners: [.topLeft, .topRight])
                .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: -5)
                .frame(width: geometry.size.width, height: visibleHeight, alignment: .top)
                .clipped()
                .transaction { transaction in
                    if abs(dragOffset) > 0 {
                        transaction.animation = nil
                    }
                }
            }
            .ignoresSafeArea(edges: includeTabBarHeight ? .bottom : [])
        }
    }

    // MARK: - Computed Properties
    private func expandedHeight(geometry: GeometryProxy) -> CGFloat {
        if includeTabBarHeight {
            let fullAvailableHeight = geometry.size.height + geometry.safeAreaInsets.bottom
            if expandedHeight <= 1 {
                return fullAvailableHeight * expandedHeight
            } else {
                return expandedHeight + geometry.safeAreaInsets.bottom
            }
        } else {
            if expandedHeight <= 1 {
                return (geometry.size.height - geometry.safeAreaInsets.bottom) * expandedHeight
            } else {
                return expandedHeight
            }
        }
    }

    private func collapsedHeight(geometry: GeometryProxy) -> CGFloat {
        if includeTabBarHeight {
            let fullAvailableHeight = geometry.size.height + geometry.safeAreaInsets.bottom
            if collapsedHeight <= 1 {
                return fullAvailableHeight * collapsedHeight
            } else {
                return collapsedHeight + geometry.safeAreaInsets.bottom
            }
        } else {
            if collapsedHeight <= 1 {
                return (geometry.size.height - geometry.safeAreaInsets.bottom) * collapsedHeight
            } else {
                return collapsedHeight
            }
        }
    }

    private func currentHeight(geometry: GeometryProxy) -> CGFloat {
        if isExpanded {
            return expandedHeight(geometry: geometry)
        } else {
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
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                isExpanded.toggle()
                if !isExpanded {
                    scrollToTopTrigger.toggle()
                }
            }
        }
    }
}
