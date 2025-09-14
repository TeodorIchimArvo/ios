//
//  View+BluredPopup.swift
//  DesignSystem
//
//  Created by Farid Shabonov on 13.09.2025.
//

import SwiftUI

extension View {
    /// Presents a popup over the current view with customizable material background
    /// - Parameters:
    ///   - isPresented: Binding to control popup visibility
    ///   - blurIntensity: The intensity of the background blur effect using Material
    ///   - dismissOnTapOutside: Whether tapping outside dismisses the popup
    ///   - onDismiss: Optional callback when popup is dismissed
    ///   - content: The popup content to display
    public func popup<Content: View>(
        isPresented: Binding<Bool>,
        blurIntensity: BlurIntensity = .standard,
        dismissOnTapOutside: Bool = true,
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        self.modifier(
            PopupContainerModifier(
                isPresented: isPresented,
                blurIntensity: blurIntensity,
                dismissOnTapOutside: dismissOnTapOutside,
                onDismiss: onDismiss,
                popupContent: content
            )
        )
    }

    /// Presents a popup with true background blur effect
    /// - Parameters:
    ///   - isPresented: Binding to control popup visibility
    ///   - blurRadius: The radius of the blur effect applied to the background
    ///   - dismissOnTapOutside: Whether tapping outside dismisses the popup
    ///   - onDismiss: Optional callback when popup is dismissed
    ///   - content: The popup content to display
    public func popupWithBlur<Content: View>(
        isPresented: Binding<Bool>,
        blurRadius: CGFloat = 20,
        dismissOnTapOutside: Bool = true,
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        self.modifier(
            BlurBackgroundModifier(
                isPresented: isPresented,
                blurRadius: blurRadius,
                dismissOnTapOutside: dismissOnTapOutside,
                onDismiss: onDismiss,
                popupContent: content
            )
        )
    }
}

// MARK: - Blur Background Modifier
private struct BlurBackgroundModifier<PopupContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    let blurRadius: CGFloat
    let dismissOnTapOutside: Bool
    let onDismiss: (() -> Void)?
    let popupContent: () -> PopupContent

    func body(content: Content) -> some View {
        content
            .blur(radius: isPresented ? blurRadius : 0)
            .overlay {
                if isPresented {
                    // Dark overlay
                    Color.black
                        .opacity(0.3)
                        .ignoresSafeArea(.all)
                        .onTapGesture {
                            if dismissOnTapOutside {
                                dismissPopup()
                            }
                        }
                        .transition(.opacity)

                    // Popup content
                    popupContent()
                        .scaleEffect(isPresented ? 1.0 : 0.8)
                        .opacity(isPresented ? 1.0 : 0.0)
                        .transition(
                            .asymmetric(
                                insertion: .scale(scale: 0.8).combined(with: .opacity),
                                removal: .scale(scale: 0.8).combined(with: .opacity)
                            )
                        )
                        .animation(.easeInOut(duration: 0.3), value: isPresented)
                }
            }
            .animation(.easeInOut(duration: 0.3), value: isPresented)
            .onChange(of: isPresented) { _, newValue in
                guard !newValue else { return }
                onDismiss?()
            }
    }

    private func dismissPopup() {
        withAnimation(.easeInOut(duration: 0.3)) {
            isPresented = false
        }
    }
}

