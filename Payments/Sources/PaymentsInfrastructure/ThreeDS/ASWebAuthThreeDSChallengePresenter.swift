import Foundation
import UIKit
import WebKit
import AuthenticationServices
import CommonLogging
import PaymentsDomain

/// Shared logger for the 3DS discovery flow. `.debug` calls are compiled out
/// of release builds, so the (potentially sensitive) 3DS URLs and query items
/// are never written to the unified log in a shipped binary. Safe at file
/// scope: this file imports UIKit and so only ever compiles for iOS, where
/// `AppLog`'s iOS 14 availability is satisfied by the package's iOS 17 floor.
private let threeDSLog = AppLog(category: "3DS")

/// 3DS challenge presenter.
///
/// **Discovery mode** — this implementation hosts a `WKWebView` in a UIKit
/// page sheet instead of using `ASWebAuthenticationSession`. The reason is
/// that `ASWebAuthenticationSession` only invokes its completion handler
/// when the URL matches the configured `callbackURLScheme`, so intermediate
/// HTTPS redirects (e.g. `https://arvo.co/...`) are invisible. We need to
/// observe them to discover which URL Tap actually lands on after 3DS.
///
/// Every navigation request is logged through `AppLog(category: "3DS")` at
/// `.debug` level (compiled out of release). The session completes on the
/// first navigation whose URL is "terminal":
/// - scheme matches the configured `callbackURLScheme` (legacy `arvo://...`)
/// - host equals `arvo.co` (or any subdomain of it)
///
/// Once we know the exact terminal URL + query shape, this can switch back
/// to `ASWebAuthenticationSession.Callback.https(host:path:)` (iOS 17.4+),
/// provided `arvo.co` is configured as an Associated Domain.
///
/// The class name is intentionally left unchanged to keep the composition
/// root diff to zero — revert is a single-file rewrite.
@MainActor
public final class ASWebAuthThreeDSChallengePresenter: NSObject, ThreeDSChallengePresenter {
    private static let terminalHost = "arvo.co"

    private let callbackURLScheme: String
    private weak var anchor: ASPresentationAnchor?

    public init(callbackURLScheme: String, anchor: ASPresentationAnchor? = nil) {
        self.callbackURLScheme = callbackURLScheme
        self.anchor = anchor
    }

    nonisolated public func present(challenge: ThreeDSChallenge) async throws {
        try await runSession(url: challenge.redirectUrl)
    }

    @MainActor
    private func runSession(url: URL) async throws {
        threeDSLog.debug("🟢 start: \(url.absoluteString)")
        threeDSLog.debug("⚙️ callback scheme = \(callbackURLScheme), terminal host = \(Self.terminalHost)")
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            let webViewController = ThreeDSWebViewController(
                url: url,
                callbackScheme: callbackURLScheme,
                terminalHost: Self.terminalHost
            ) { result in
                switch result {
                case .success(let terminal):
                    Self.logTerminal(terminal)
                    threeDSLog.debug("🏁 end: success")
                    continuation.resume()
                case .failure(let error):
                    threeDSLog.debug("🛑 end: failure \(error)")
                    continuation.resume(throwing: error)
                }
            }

            let navigationController = UINavigationController(rootViewController: webViewController)
            navigationController.modalPresentationStyle = .pageSheet
            navigationController.presentationController?.delegate = webViewController

            guard let host = resolveHost() else {
                threeDSLog.debug("⚠️ no host view controller found — aborting")
                continuation.resume(throwing: PaymentError.unknown(message: "No view controller available to host the 3DS sheet"))
                return
            }
            threeDSLog.debug("📲 presenting sheet on \(type(of: host))")
            host.present(navigationController, animated: true)
        }
    }

    // MARK: - Logging

    private static func logTerminal(_ url: URL?) {
        guard let url else {
            threeDSLog.debug("🎯 terminal URL: <none>")
            return
        }
        threeDSLog.debug("🎯 terminal URL: \(url.absoluteString)")
        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let items = components?.queryItems ?? []
        if items.isEmpty {
            threeDSLog.debug("🔑 query items: <none>")
            return
        }
        for item in items {
            threeDSLog.debug("🔑 query: \(item.name) = \(item.value ?? "<nil>")")
        }
    }

    // MARK: - Host resolution

    private func resolveHost() -> UIViewController? {
        if let anchor, let root = anchor.rootViewController {
            return topMost(of: root)
        }
        let scenes = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
        let scene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
        let windows = scene?.windows ?? []
        let window = windows.first(where: { $0.isKeyWindow })
            ?? windows.first(where: { !$0.isHidden })
            ?? windows.first
        guard let root = window?.rootViewController else { return nil }
        return topMost(of: root)
    }

    private func topMost(of root: UIViewController) -> UIViewController {
        var top = root
        while let presented = top.presentedViewController {
            top = presented
        }
        return top
    }
}

// MARK: - Web view host

@MainActor
private final class ThreeDSWebViewController: UIViewController, WKNavigationDelegate, UIAdaptivePresentationControllerDelegate {
    private let initialURL: URL
    private let callbackScheme: String
    private let terminalHost: String
    private let onFinish: (Result<URL?, Error>) -> Void
    private var didFinish = false
    private var webView: WKWebView!

    init(
        url: URL,
        callbackScheme: String,
        terminalHost: String,
        onFinish: @escaping (Result<URL?, Error>) -> Void
    ) {
        self.initialURL = url
        self.callbackScheme = callbackScheme
        self.terminalHost = terminalHost
        self.onFinish = onFinish
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Verify Payment"
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel,
            target: self,
            action: #selector(cancelTapped)
        )

        let configuration = WKWebViewConfiguration()
        // Keep the verification session isolated from the app's regular
        // WebKit cookie jar — mirrors `ASWebAuthenticationSession` defaults.
        configuration.websiteDataStore = .nonPersistent()
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = self
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        self.webView = webView
        webView.load(URLRequest(url: initialURL))
    }

    @objc private func cancelTapped() {
        threeDSLog.debug("🙅 user tapped Cancel")
        finish(.failure(PaymentError.threeDSCancelled))
    }

    // MARK: WKNavigationDelegate

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        let url = navigationAction.request.url
        threeDSLog.debug("🧭 navigate → \(url?.absoluteString ?? "<nil>")")
        if let url, isTerminal(url) {
            threeDSLog.debug("✅ terminal match: \(url.absoluteString)")
            decisionHandler(.cancel)
            finish(.success(url))
            return
        }
        decisionHandler(.allow)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        threeDSLog.debug("💥 didFail: \(error.localizedDescription)")
        finish(.failure(PaymentError.network(message: error.localizedDescription)))
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        let nsError = error as NSError
        // WebKit reports the deliberate `.cancel` from `decidePolicyFor` as
        // `NSURLErrorCancelled` here. That's our own success path — ignore.
        if nsError.domain == NSURLErrorDomain && nsError.code == NSURLErrorCancelled {
            return
        }
        threeDSLog.debug("💥 didFailProvisional: \(error.localizedDescription)")
        finish(.failure(PaymentError.network(message: error.localizedDescription)))
    }

    // MARK: UIAdaptivePresentationControllerDelegate

    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        // Fires only for interactive swipe-to-dismiss; `didFinish` guards
        // against double-firing when we dismissed ourselves.
        threeDSLog.debug("👋 sheet dismissed by user (swipe)")
        finish(.failure(PaymentError.threeDSCancelled))
    }

    // MARK: Helpers

    private func isTerminal(_ url: URL) -> Bool {
        if let scheme = url.scheme?.lowercased(), scheme == callbackScheme.lowercased() {
            return true
        }
        guard let host = url.host?.lowercased() else { return false }
        return host == terminalHost || host.hasSuffix("." + terminalHost)
    }

    private func finish(_ result: Result<URL?, Error>) {
        guard !didFinish else { return }
        didFinish = true
        let dispatch: () -> Void = { [weak self] in
            self?.onFinish(result)
        }
        if presentingViewController != nil {
            dismiss(animated: true, completion: dispatch)
        } else {
            dispatch()
        }
    }
}
