import SwiftUI
import PassKit

public struct ApplePayButton: UIViewRepresentable {
    public enum Style {
        case black
        case white
        case whiteOutline

        var passKit: PKPaymentButtonStyle {
            switch self {
            case .black: return .black
            case .white: return .white
            case .whiteOutline: return .whiteOutline
            }
        }
    }

    private let action: () -> Void
    private let style: Style
    private let type: PKPaymentButtonType

    public init(style: Style = .black, type: PKPaymentButtonType = .plain, action: @escaping () -> Void) {
        self.style = style
        self.type = type
        self.action = action
    }

    public func makeUIView(context: Context) -> PKPaymentButton {
        let button = PKPaymentButton(paymentButtonType: type, paymentButtonStyle: style.passKit)
        button.addTarget(context.coordinator, action: #selector(Coordinator.handleTap), for: .touchUpInside)
        return button
    }

    public func updateUIView(_ uiView: PKPaymentButton, context: Context) {
        context.coordinator.action = action
    }

    public func makeCoordinator() -> Coordinator {
        Coordinator(action: action)
    }

    public final class Coordinator {
        var action: () -> Void

        init(action: @escaping () -> Void) {
            self.action = action
        }

        @objc func handleTap() {
            action()
        }
    }
}
