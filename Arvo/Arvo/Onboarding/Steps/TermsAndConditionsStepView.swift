//
//  TermsAndConditionsStepView.swift
//  Arvo
//

import SwiftUI
import DesignSystem
import Networking
import PDFKit

struct TermsAndConditionsStepView: View {
    @ObservedObject var viewModel: OnboardingViewModel

    enum LoadState: Equatable {
        case loading
        case loaded(PDFDocument)
        case failed(String)
    }

    @State private var loadState: LoadState = .loading
    @State private var hasScrolledToBottom: Bool = false

    var body: some View {
        ZStack(alignment: .bottom) {
            contentCard
            if showScrollHint {
                scrollHint
            }
        }
        // Bound the T&C card so the surrounding sheet sizes naturally
        // (like the KYC flow) instead of stretching to fill all available
        // height. The PDF scrolls inside this bounded frame.
        .frame(maxWidth: .infinity)
        .frame(height: min(420, UIScreen.main.bounds.height * 0.45))
        .onAppear { Task { await loadTerms() } }
    }

    // MARK: - Subviews

    private var contentCard: some View {
        Group {
            switch loadState {
            case .loading:
                loadingState
            case .loaded(let document):
                TermsPDFView(
                    document: document,
                    onScrolledToBottom: { markScrolledToBottom() },
                    onFitsInViewport: { markScrolledToBottom() }
                )
                .padding(8)
            case .failed(let message):
                failedState(message)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(KYCColors.cardFillMedium)
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(KYCColors.cardOutline1, lineWidth: 1))
    }

    private var loadingState: some View {
        VStack(spacing: 12) {
            ProgressView()
                .controlSize(.large)
                .tint(.primaryOrange)
            Text("Loading current Terms and Conditions…")
                .font(.blinker(size: 14))
                .foregroundColor(KYCColors.sand5)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func failedState(_ message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 28))
                .foregroundColor(KYCColors.warningBase)
            Text("Couldn't load the Terms.")
                .font(.blinkerSemiBold(size: 14))
                .foregroundColor(KYCColors.sand2)
            Text(message)
                .font(.blinker(size: 12))
                .foregroundColor(KYCColors.sand5)
                .multilineTextAlignment(.center)
            Button("Retry") {
                Task { await loadTerms() }
            }
            .font(.blinkerSemiBold(size: 14))
            .foregroundColor(.primaryOrange)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var scrollHint: some View {
        HStack(spacing: 4) {
            Spacer()
            Text("Scroll To The Bottom")
                .font(.blinker(size: 12))
                .foregroundColor(KYCColors.sand5)
            Image(systemName: "chevron.down")
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(KYCColors.sand5)
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 6)
    }

    private var showScrollHint: Bool {
        if case .loaded = loadState {
            return !hasScrolledToBottom
        }
        return false
    }

    // MARK: - Behavior

    private func markScrolledToBottom() {
        guard !hasScrolledToBottom else { return }
        hasScrolledToBottom = true
        viewModel.updateUserData(\.termsAccepted, value: true)
    }

    @MainActor
    private func loadTerms() async {
        loadState = .loading
        hasScrolledToBottom = false
        do {
            let terms = try await EdgeFunctionsService.shared.getCurrentTerms()
            guard let url = URL(string: terms.contentUrl) else {
                loadState = .failed("Backend returned an invalid Terms URL.")
                return
            }
            let (data, response) = try await URLSession.shared.data(from: url)
            if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
                loadState = .failed("Terms content request returned HTTP \(http.statusCode).")
                return
            }
            guard let document = PDFDocument(data: data) else {
                loadState = .failed("Couldn't read the Terms PDF.")
                return
            }
            loadState = .loaded(document)
        } catch {
            print("⚠️ Failed to load terms content: \(error.localizedDescription)")
            loadState = .failed(error.localizedDescription)
        }
    }
}

// MARK: - PDF view bridge

private struct TermsPDFView: UIViewRepresentable {
    let document: PDFDocument
    let onScrolledToBottom: () -> Void
    let onFitsInViewport: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(
            onScrolledToBottom: onScrolledToBottom,
            onFitsInViewport: onFitsInViewport
        )
    }

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.document = document
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        view.backgroundColor = .clear
        view.usePageViewController(false)
        if let scrollView = view.firstScrollView {
            scrollView.delegate = context.coordinator
            scrollView.showsVerticalScrollIndicator = true
        }
        context.coordinator.evaluateInitialFit(view: view)
        return view
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        if uiView.document !== document {
            uiView.document = document
        }
    }

    final class Coordinator: NSObject, UIScrollViewDelegate {
        let onScrolledToBottom: () -> Void
        let onFitsInViewport: () -> Void

        init(
            onScrolledToBottom: @escaping () -> Void,
            onFitsInViewport: @escaping () -> Void
        ) {
            self.onScrolledToBottom = onScrolledToBottom
            self.onFitsInViewport = onFitsInViewport
        }

        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            let offsetY = scrollView.contentOffset.y + scrollView.bounds.height
            let bottom = scrollView.contentSize.height
            if bottom > 0, offsetY >= bottom - 32 {
                onScrolledToBottom()
            }
        }

        func evaluateInitialFit(view: PDFView) {
            // After PDFView lays out, check whether the whole document already
            // fits — short Terms shouldn't gate Accept behind an impossible
            // scroll. We re-check on a couple of run-loop ticks because
            // contentSize isn't valid the moment the view is created.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                self?.checkFit(view: view)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.checkFit(view: view)
            }
        }

        private func checkFit(view: PDFView) {
            guard let scrollView = view.firstScrollView else { return }
            if scrollView.contentSize.height > 0,
               scrollView.contentSize.height <= scrollView.bounds.height + 1 {
                onFitsInViewport()
            }
        }
    }
}

private extension PDFView {
    var firstScrollView: UIScrollView? {
        for subview in subviews {
            if let scrollView = subview as? UIScrollView {
                return scrollView
            }
            for inner in subview.subviews {
                if let scrollView = inner as? UIScrollView {
                    return scrollView
                }
            }
        }
        return nil
    }
}
