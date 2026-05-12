//
//  View+ResizableSheet.swift
//  DesignSystem
//
//  A drop-in replacement for SwiftUI's `.sheet(isPresented:)` that sizes the
//  sheet to its content's intrinsic height — and shrinks reliably when that
//  height drops (the SwiftUI `.presentationDetents([.height(x)])` path is
//  flaky on downward changes).
//
//  Implementation uses UIKit directly: `UIHostingController` with
//  `sizingOptions = .preferredContentSize` exposes the SwiftUI content's
//  intrinsic height as the VC's preferredContentSize, and a UIKit
//  `UISheetPresentationController.Detent.custom` resolver reads it on every
//  `invalidateDetents()` — which we trigger from
//  `preferredContentSizeDidChange(forChildContentContainer:)`.
//

import SwiftUI
import UIKit

public extension View {
    /// Presents a sheet sized to its content's intrinsic height.
    func resizableSheet<SheetContent: View>(
        isPresented: Binding<Bool>,
        cornerRadius: CGFloat? = nil,
        showsDragIndicator: Bool = true,
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> SheetContent
    ) -> some View {
        background(
            ResizableSheetPresenter(
                isPresented: isPresented,
                cornerRadius: cornerRadius,
                showsDragIndicator: showsDragIndicator,
                onDismiss: onDismiss,
                content: content
            )
        )
    }

    /// `item` variant — same behaviour, identifies the sheet by an `Identifiable` payload.
    func resizableSheet<Item: Identifiable, SheetContent: View>(
        item: Binding<Item?>,
        cornerRadius: CGFloat? = nil,
        showsDragIndicator: Bool = true,
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder content: @escaping (Item) -> SheetContent
    ) -> some View {
        let isPresented = Binding<Bool>(
            get: { item.wrappedValue != nil },
            set: { newValue in if !newValue { item.wrappedValue = nil } }
        )
        return background(
            ResizableSheetItemPresenter(
                item: item,
                isPresented: isPresented,
                cornerRadius: cornerRadius,
                showsDragIndicator: showsDragIndicator,
                onDismiss: onDismiss,
                content: content
            )
        )
    }
}

// MARK: - Hosting controller

/// `UIHostingController` subclass that owns its sheet's custom detent and
/// re-runs the detent resolver whenever SwiftUI reports a new intrinsic size.
private final class ResizableSheetHostingController<Content: View>: UIHostingController<Content> {
    let cornerRadius: CGFloat?
    let showsDragIndicator: Bool
    var onDismissed: (() -> Void)?
    private var sizeObservation: NSKeyValueObservation?

    init(rootView: Content, cornerRadius: CGFloat?, showsDragIndicator: Bool) {
        self.cornerRadius = cornerRadius
        self.showsDragIndicator = showsDragIndicator
        super.init(rootView: rootView)
        // SwiftUI content's intrinsic size becomes our preferredContentSize.
        sizingOptions = .preferredContentSize
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureSheet()
        sizeObservation = observe(\.preferredContentSize, options: [.old, .new]) { [weak self] _, change in
            guard let oldSize = change.oldValue,
                  let newSize = change.newValue,
                  oldSize.height != newSize.height else { return }
            self?.animateSheetResize()
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        // Catches every dismissal path — user swipe, swiftui
        // `@Environment(\.dismiss)`, our own `host.dismiss(animated:)`, and
        // app-level `presentingViewController.dismiss(...)`. The
        // `UIAdaptivePresentationControllerDelegate` only fires for the
        // swipe case, which leaves `isPresented` stuck at `true` for
        // programmatic dismissals.
        if isBeingDismissed || presentingViewController == nil {
            onDismissed?()
            onDismissed = nil
        }
    }
 
    private func animateSheetResize() {
        DispatchQueue.main.async { [weak self] in
            guard let sheet = self?.sheetPresentationController,
                  let container = sheet.containerView else { return }
            // 0.25s + matched curve aligns with SwiftUI's default
            // `.easeInOut(duration: 0.25)` so the cross-fade between content
            // swaps and the sheet height transition finish together.
            UIView.animate(
                withDuration: 0.25,
                delay: 0,
                usingSpringWithDamping: 0.9,
                initialSpringVelocity: 0.5,
                options: [.allowUserInteraction, .beginFromCurrentState, .curveEaseInOut]
            ) {
                sheet.invalidateDetents()
                container.layoutIfNeeded()
            }
        }
    }

    private func configureSheet() {
        guard let sheet = sheetPresentationController else { return }
        sheet.detents = [
            .custom(identifier: .resizable) { [weak self] context in
                guard let self else { return context.maximumDetentValue }
                let preferred = self.preferredContentSize.height
                if preferred <= 0 { return context.maximumDetentValue }
                return min(preferred, context.maximumDetentValue)
            }
        ]
        sheet.prefersGrabberVisible = showsDragIndicator
        if let cornerRadius {
            sheet.preferredCornerRadius = cornerRadius
        }
        // Touching the scroll inside the sheet should scroll the content,
        // not resize the sheet — the sheet height is fully driven by the
        // content's intrinsic size.
        sheet.prefersScrollingExpandsWhenScrolledToEdge = false
    }
}

private extension UISheetPresentationController.Detent.Identifier {
    static let resizable = UISheetPresentationController.Detent.Identifier("resizable")
}

// MARK: - SwiftUI <-> UIKit bridge

private struct ResizableSheetPresenter<Content: View>: UIViewControllerRepresentable {
    @Binding var isPresented: Bool
    let cornerRadius: CGFloat?
    let showsDragIndicator: Bool
    let onDismiss: (() -> Void)?
    @ViewBuilder let content: () -> Content

    func makeCoordinator() -> Coordinator {
        Coordinator(isPresented: $isPresented, onDismiss: onDismiss)
    }

    func makeUIViewController(context: Context) -> UIViewController {
        UIViewController()
    }

    func updateUIViewController(_ host: UIViewController, context: Context) {
        let coordinator = context.coordinator
        if isPresented {
            // Once the sheet is up, the SwiftUI hierarchy inside the
            // UIHostingController owns its own state. Reassigning rootView
            // here would tear down @ObservedObject subscriptions and break
            // live updates from things like `WalletRepository`'s
            // @Published cards / bankAccounts.
            guard coordinator.hosting == nil else { return }
            let presented = ResizableSheetHostingController(
                rootView: content(),
                cornerRadius: cornerRadius,
                showsDragIndicator: showsDragIndicator
            )
            presented.onDismissed = { [weak coordinator] in
                coordinator?.handleDismissed()
            }
            coordinator.hosting = presented
            Task { @MainActor in
                host.present(presented, animated: true)
            }
        } else if let hosted = coordinator.hosting {
            coordinator.hosting = nil
            hosted.dismiss(animated: true)
        }
    }

    @MainActor
    final class Coordinator: NSObject {
        @Binding var isPresented: Bool
        let onDismiss: (() -> Void)?
        weak var hosting: ResizableSheetHostingController<Content>?

        init(isPresented: Binding<Bool>, onDismiss: (() -> Void)?) {
            self._isPresented = isPresented
            self.onDismiss = onDismiss
        }

        func handleDismissed() {
            hosting = nil
            if isPresented { isPresented = false }
            onDismiss?()
        }
    }
}

private struct ResizableSheetItemPresenter<Item: Identifiable, Content: View>: UIViewControllerRepresentable {
    @Binding var item: Item?
    @Binding var isPresented: Bool
    let cornerRadius: CGFloat?
    let showsDragIndicator: Bool
    let onDismiss: (() -> Void)?
    @ViewBuilder let content: (Item) -> Content

    func makeCoordinator() -> Coordinator {
        Coordinator(item: $item, onDismiss: onDismiss)
    }

    func makeUIViewController(context: Context) -> UIViewController {
        UIViewController()
    }

    func updateUIViewController(_ host: UIViewController, context: Context) {
        let coordinator = context.coordinator
        if let item {
            guard coordinator.hosting == nil else { return }
            let presented = ResizableSheetHostingController(
                rootView: content(item),
                cornerRadius: cornerRadius,
                showsDragIndicator: showsDragIndicator
            )
            presented.onDismissed = { [weak coordinator] in
                coordinator?.handleDismissed()
            }
            coordinator.hosting = presented
            Task { @MainActor in
                host.present(presented, animated: true)
            }
        } else if let hosted = coordinator.hosting {
            coordinator.hosting = nil
            hosted.dismiss(animated: true)
        }
    }

    @MainActor
    final class Coordinator: NSObject {
        @Binding var item: Item?
        let onDismiss: (() -> Void)?
        weak var hosting: ResizableSheetHostingController<Content>?

        init(item: Binding<Item?>, onDismiss: (() -> Void)?) {
            self._item = item
            self.onDismiss = onDismiss
        }

        func handleDismissed() {
            hosting = nil
            if item != nil { item = nil }
            onDismiss?()
        }
    }
}
