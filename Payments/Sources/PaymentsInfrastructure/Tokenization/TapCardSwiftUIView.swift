import SwiftUI
import UIKit
import Card_iOS
import PaymentsDomain

/// Hosts the Tap SDK's `TapCardView` inside SwiftUI. The card form fields
/// (number / expiry / CVV) are rendered by the SDK itself — the app process
/// never reads them, which keeps Arvo under PCI SAQ-A scope.
public struct TapCardSwiftUIView: UIViewRepresentable {
    private let configDict: [String: Any]
    private let coordinator: TapCardSwiftUICoordinator

    public init(configDict: [String: Any], coordinator: TapCardSwiftUICoordinator) {
        self.configDict = configDict
        self.coordinator = coordinator
    }

    public func makeUIView(context: Context) -> TapCardView {
        let view = TapCardView()
        view.translatesAutoresizingMaskIntoConstraints = false
        coordinator.bind(view: view, configDict: configDict)
        return view
    }

    public func updateUIView(_ uiView: TapCardView, context: Context) {
    }

    public func makeCoordinator() -> TapCardSwiftUICoordinator {
        coordinator
    }
}

/// Bridges `TapCardViewDelegate` callbacks to closures the calling layer can
/// observe (typically a `TapCardTokenizationGateway` plus a presentation
/// hook for height changes).
public final class TapCardSwiftUICoordinator: NSObject, TapCardViewDelegate {
    public var onReadyHandler: (@Sendable () -> Void)?
    public var onValidityChange: (@Sendable (Bool) -> Void)?
    public var onHeightChange: (@Sendable (Double) -> Void)?
    public var onSuccess: (@Sendable (String) -> Void)?
    public var onError: (@Sendable (String) -> Void)?

    private weak var cardView: TapCardView?

    public override init() {}

    fileprivate func bind(view: TapCardView, configDict: [String: Any]) {
        self.cardView = view
        view.initTapCardSDK(configDict: configDict, delegate: self)
    }

    /// Triggers tokenization — call after `onValidityChange(true)`.
    public func generateToken() {
        cardView?.generateTapToken()
    }

    public func onReady() {
        onReadyHandler?()
    }

    public func onFocus() {
    }

    public func onBinIdentification(data: String) {
    }

    public func onValidInput(valid: Bool) {
        onValidityChange?(valid)
    }

    public func onInvalidInput(invalid: Bool) {
        onValidityChange?(!invalid)
    }

    public func onHeightChange(height: Double) {
        onHeightChange?(height)
    }

    public func onChangeSaveCard(enabled: Bool) {
    }

    public func onSuccess(data: String) {
        onSuccess?(data)
    }

    public func onError(data: String) {
        onError?(data)
    }
}
