import SwiftUI
import PaymentsDomain

/// Reusable surface for "pay with a new card" — embeds the Tap SDK form,
/// exposes a "Save card for next time" toggle, and emits `(CardToken, save)`
/// on success. Used by the deposit flow today and future checkout flow.
public struct PayWithNewCardSheet: View {
    public struct Strings: Sendable {
        public let title: String
        public let saveCardLabel: String
        public let confirmButtonTitle: String
        public let savingHint: String?

        public init(title: String, saveCardLabel: String, confirmButtonTitle: String, savingHint: String? = nil) {
            self.title = title
            self.saveCardLabel = saveCardLabel
            self.confirmButtonTitle = confirmButtonTitle
            self.savingHint = savingHint
        }
    }

    private let strings: Strings
    private let configDict: [String: Any]
    private let coordinator: TapCardSwiftUICoordinator
    private let allowSave: Bool
    @State private var saveForLater: Bool
    @State private var formValid: Bool = false
    @State private var formHeight: CGFloat = 220
    @State private var isSubmitting: Bool = false
    private let onSubmit: @Sendable (Bool) -> Void
    private let onDismiss: (@Sendable () -> Void)?

    public init(
        strings: Strings,
        configDict: [String: Any],
        coordinator: TapCardSwiftUICoordinator,
        allowSave: Bool = true,
        defaultSaveForLater: Bool = true,
        onSubmit: @escaping @Sendable (Bool) -> Void,
        onDismiss: (@Sendable () -> Void)? = nil
    ) {
        self.strings = strings
        self.configDict = configDict
        self.coordinator = coordinator
        self.allowSave = allowSave
        self._saveForLater = State(initialValue: defaultSaveForLater)
        self.onSubmit = onSubmit
        self.onDismiss = onDismiss
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(strings.title).font(.title3).bold()
            TapCardSwiftUIView(configDict: configDict, coordinator: coordinator)
                .frame(height: formHeight)
                .onAppear { wireCoordinator() }
                .onDisappear { onDismiss?() }
            if allowSave {
                Toggle(strings.saveCardLabel, isOn: $saveForLater)
                if let hint = strings.savingHint {
                    Text(hint).font(.footnote).foregroundColor(.secondary)
                }
            }
            Button(action: submit) {
                Text(strings.confirmButtonTitle)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .disabled(!formValid || isSubmitting)
            .background(formValid ? Color.accentColor : Color.gray.opacity(0.4))
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding()
    }

    private func wireCoordinator() {
        coordinator.onValidityChange = { valid in
            Task { @MainActor in formValid = valid }
        }
        coordinator.onHeightChange = { height in
            Task { @MainActor in formHeight = max(220, CGFloat(height)) }
        }
    }

    private func submit() {
        guard formValid, !isSubmitting else { return }
        isSubmitting = true
        coordinator.generateToken()
        onSubmit(allowSave ? saveForLater : false)
    }
}
