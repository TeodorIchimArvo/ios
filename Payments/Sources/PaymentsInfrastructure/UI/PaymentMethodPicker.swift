import SwiftUI
import PaymentsDomain

/// Reusable list that lets the user pick a payment method. Apple Pay row is
/// gated by availability; saved-card rows come from a `[SavedCard]` array
/// fetched via `ListSavedCardsUseCase`; "Use a new card" is always present.
public struct PaymentMethodPicker: View {
    public struct Strings: Sendable {
        public let applePayLabel: String
        public let useNewCardLabel: String
        public let savedCardLabelFormat: (CardBrand?, String?) -> String

        public init(
            applePayLabel: String,
            useNewCardLabel: String,
            savedCardLabelFormat: @escaping (CardBrand?, String?) -> String
        ) {
            self.applePayLabel = applePayLabel
            self.useNewCardLabel = useNewCardLabel
            self.savedCardLabelFormat = savedCardLabelFormat
        }
    }

    private let strings: Strings
    private let savedCards: [SavedCard]
    private let isApplePayAvailable: Bool
    @Binding private var selection: PaymentMethodSelection?

    public init(
        strings: Strings,
        savedCards: [SavedCard],
        isApplePayAvailable: Bool,
        selection: Binding<PaymentMethodSelection?>
    ) {
        self.strings = strings
        self.savedCards = savedCards
        self.isApplePayAvailable = isApplePayAvailable
        self._selection = selection
    }

    public var body: some View {
        VStack(spacing: 8) {
            if isApplePayAvailable { applePayRow }
            ForEach(savedCards) { card in savedCardRow(card: card) }
            useNewCardRow
        }
    }

    private var applePayRow: some View {
        row(label: strings.applePayLabel, isSelected: selection == .applePay) {
            selection = .applePay
        }
    }

    private func savedCardRow(card: SavedCard) -> some View {
        row(
            label: strings.savedCardLabelFormat(card.brand, card.lastFour),
            isSelected: selection == .savedCard(id: card.id)
        ) {
            selection = .savedCard(id: card.id)
        }
    }

    private var useNewCardRow: some View {
        row(label: strings.useNewCardLabel, isSelected: isNewCardSelected) {
            selection = .newCard(saveForLater: true)
        }
    }

    private var isNewCardSelected: Bool {
        if case .newCard = selection { return true }
        return false
    }

    private func row(label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(label)
                Spacer()
                if isSelected { Image(systemName: "checkmark.circle.fill") }
            }
            .padding()
            .background(isSelected ? Color.accentColor.opacity(0.1) : Color.gray.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}
