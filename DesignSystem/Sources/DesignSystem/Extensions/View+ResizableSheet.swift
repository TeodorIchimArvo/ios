//
//  View+ResizableSheet.swift
//  DesignSystem
//
//  A drop-in replacement for SwiftUI's `.sheet(isPresented:)` that sizes the
//  sheet to its content's intrinsic height — and shrinks reliably when that
//  height drops (the SwiftUI `.presentationDetents([.height(x)])` path is
//  flaky on downward changes).
//
//  Implementation uses UIKit directly. The content's intrinsic height is
//  measured via a `GeometryReader` background (kept free of SwiftUI's
//  keyboard-avoidance inflation with `.ignoresSafeArea(.keyboard)`) and a
//  `UISheetPresentationController.Detent.custom` resolver returns that
//  height, so the sheet hugs the content. The keyboard is intentionally NOT
//  added to the detent — `UISheetPresentationController` already lifts the
//  whole sheet clear of the keyboard, so the sheet stays content-sized and
//  rides up with the system animation (no empty band, no competing resize
//  animation). The content is pinned to the top and fills the sheet so
//  `UIHostingController`'s default vertical centering can't strand it in
//  the middle. The detent is re-resolved (via `invalidateDetents()`)
//  whenever the content height changes.
//

import SwiftUI
import UIKit

public extension View {
    /// Presents a sheet sized to its content's intrinsic height.
    ///
    /// - parameter cornerRadius: Radius applied to the **top** corners only.
    ///   The bottom corners keep the system sheet's default rounding. Defaults
    ///   to nil → fully system-default rounding.
    /// - parameter backgroundColor: Color applied to the sheet's hosting view.
    ///   Fills any area the SwiftUI content doesn't cover (e.g. when content
    ///   is shorter than the clamped detent). Defaults to nil → system background.
    func resizableSheet<SheetContent: View>(
        isPresented: Binding<Bool>,
        cornerRadius: CGFloat? = nil,
        showsDragIndicator: Bool = true,
        backgroundColor: Color? = nil,
        onDismiss: (() -> Void)? = nil,
        @ViewBuilder content: @escaping () -> SheetContent
    ) -> some View {
        background(
            ResizableSheetPresenter(
                isPresented: isPresented,
                cornerRadius: cornerRadius,
                showsDragIndicator: showsDragIndicator,
                backgroundColor: backgroundColor,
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
        backgroundColor: Color? = nil,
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
                backgroundColor: backgroundColor,
                onDismiss: onDismiss,
                content: content
            )
        )
    }
}

// MARK: - Content container

/// Preference carrying the SwiftUI content's intrinsic height up to the
/// hosting controller.
private struct ResizableContentHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

/// Wraps the caller's content so the hosting controller can:
///  - measure the content's *intrinsic* height (the `GeometryReader`
///    background is attached before the fill frame, so it reports the
///    content's natural size, not the sheet's),
///  - pin that content to the top and let it fill the sheet so
///    `UIHostingController`'s default vertical *centering* can't strand a
///    short content block in the middle of a taller sheet, and
///  - keep the measured height free of SwiftUI's keyboard-avoidance
///    inflation (`.ignoresSafeArea(.keyboard)`) so the sheet stays
///    content-sized; `UISheetPresentationController` lifts it over the
///    keyboard on its own.
private struct ResizableSheetContainer<Content: View>: View {
    let content: Content
    let onHeightChange: (CGFloat) -> Void

    var body: some View {
        content
            .ignoresSafeArea(.keyboard, edges: .bottom)
            .background(
                GeometryReader { proxy in
                    Color.clear.preference(
                        key: ResizableContentHeightKey.self,
                        value: proxy.size.height
                    )
                }
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .onPreferenceChange(ResizableContentHeightKey.self, perform: onHeightChange)
    }
}

// MARK: - Hosting controller

/// `UIHostingController` subclass that owns its sheet's custom detent and
/// re-runs the detent resolver whenever the content's intrinsic height changes.
private final class ResizableSheetHostingController<Content: View>: UIHostingController<ResizableSheetContainer<Content>> {
    let cornerRadius: CGFloat?
    let showsDragIndicator: Bool
    let backgroundColor: Color?
    var onDismissed: (() -> Void)?

    /// Content's intrinsic height, reported by `ResizableSheetContainer`.
    private var contentHeight: CGFloat = 0

    /// Indirection so `rootView` (built before `super.init`) can call back
    /// into `self` for height changes.
    private final class HeightCallbackBox {
        var callback: ((CGFloat) -> Void)?
    }
    private let heightBox = HeightCallbackBox()

    init(content: Content, cornerRadius: CGFloat?, showsDragIndicator: Bool, backgroundColor: Color?) {
        self.cornerRadius = cornerRadius
        self.showsDragIndicator = showsDragIndicator
        self.backgroundColor = backgroundColor
        let box = heightBox
        super.init(
            rootView: ResizableSheetContainer(
                content: content,
                onHeightChange: { [box] height in box.callback?(height) }
            )
        )
        heightBox.callback = { [weak self] height in
            self?.updateContentHeight(height)
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        if let backgroundColor {
            // Painting the hosting view directly (rather than relying on
            // `.presentationBackground`) covers the area the SwiftUI content
            // doesn't fill — i.e. the keyboard band below the content.
            view.backgroundColor = UIColor(backgroundColor)
        }
        configureSheet()
        applyTopCornerRadius()
    }

    /// Rounds only the *top* corners to the custom `cornerRadius`. The bottom
    /// keeps the system sheet's default rounding (`preferredCornerRadius` is
    /// deliberately left unset because it applies uniformly to all four
    /// corners). No-op when no custom radius was supplied.
    private func applyTopCornerRadius() {
        guard let cornerRadius else { return }
        view.layer.cornerRadius = cornerRadius
        view.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        view.layer.masksToBounds = true
    }

    private func updateContentHeight(_ height: CGFloat) {
        guard height > 0, abs(height - contentHeight) > 0.5 else { return }
        let isFirstMeasurement = contentHeight == 0
        contentHeight = height
        // First measurement lands while the sheet is still presenting —
        // resolve the detent without our own animation so it doesn't fight
        // the present transition (otherwise the sheet flashes full height
        // then shrinks). Later changes animate the resize.
        if isFirstMeasurement {
            sheetPresentationController?.invalidateDetents()
            return
        }
        animateSheetResize()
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
                if self.contentHeight <= 0 { return context.maximumDetentValue }
                // Detent is the content's intrinsic height only. The
                // keyboard is NOT added: `UISheetPresentationController`
                // already lifts the whole sheet clear of the keyboard, so
                // adding it here would double-count and leave an empty band.
                return min(self.contentHeight, context.maximumDetentValue)
            }
        ]
        sheet.prefersGrabberVisible = showsDragIndicator
        // `preferredCornerRadius` is intentionally NOT set: it rounds all four
        // corners uniformly. The custom radius is applied to the top corners
        // only in `applyTopCornerRadius()`; the bottom keeps the system
        // default rounding.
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
    let backgroundColor: Color?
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
                content: content(),
                cornerRadius: cornerRadius,
                showsDragIndicator: showsDragIndicator,
                backgroundColor: backgroundColor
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
    let backgroundColor: Color?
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
                content: content(item),
                cornerRadius: cornerRadius,
                showsDragIndicator: showsDragIndicator,
                backgroundColor: backgroundColor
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
