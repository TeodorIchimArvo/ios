### Cards & Layouts
- `PropertyCard`
- `StepCard`
- `StepCardCarousel`
- `FinancialsCard`
- `NextStepsCard`
- `ExitStrategyCard`
- `ExpandableCard`
- `CartItemCard`
- `ScrollableBottomSheet`
- `PopupContainer`
- `CardMessage`

### Button styles (DesignSystem `ButtonStyle`s)
- `SecondaryOutlineButtonStyle` — `.buttonStyle(.secondaryOutline)`. Full-width white fill, `mortar3` (#BFBFBA) 1pt border, 12pt radius, `textVeryDark` label. Plain `ButtonStyle` (composes with SwiftUI `Button`, fires reliably inside sheets — unlike `PrimaryButton`, whose internal long-press gesture swallows taps).
- `PrimaryFilledButtonStyle` — `.buttonStyle(.primaryFilled)`. Visual twin of `PrimaryButton(style: .primary)` (orange fill, white label, 12pt radius) as a plain `ButtonStyle` for the same sheet-safe reason.

### View extensions
- `View+ResizableSheet` — `.resizableSheet(isPresented:cornerRadius:showsDragIndicator:onDismiss:content:)` and `.resizableSheet(item:…)`. Drop-in replacement for `.sheet(...)` that measures content with a private PreferenceKey + GeometryReader and binds the result into `.presentationDetents([.height(...)])`. Animates as the inner content's height changes.

### Shared helpers (`Arvo/Arvo/`)
- `Shared/ConvenienceFeeInfo.swift` — single source of truth for the Convenience Fee explanatory drawer. `enum ConvenienceFeeInfo.drawerContent` (Figma-verbatim title/body) + `ConvenienceFeeInfoButton(activeInfoDrawer:)`, a reusable ⓘ trigger (44×44pt hit area via inset `contentShape`, small layout footprint). Presented through the existing `.infoDrawer(_:)` modifier (`Properties/PropertyDetails/InfoDrawerSheet.swift`). Used wherever a "Convenience Fee" label appears: `Properties/Cart/CheckoutEntryView.swift`, `Properties/Cart/ChoosePaymentMethodView.swift`, `Wallet/DepositAmountView.swift`.
- `Helpers/AmountFormatter.swift` — `AmountFormatter.major(_ amount: Amount) -> String`. Single source for the grouped whole-major-unit money string (e.g. `5,400`); caches one `NumberFormatter`. Replaces the per-view-model `formatMajor` copies in `CheckoutViewModel` / `DepositViewModel`. Used by any VM that publishes a money display string.
- `Properties/Cart/ReservationCountdown.swift` — `@MainActor` helper owning the per-second order-reservation timer. `start(expiresAt:onTick:onExpire:)`, `cancel()`, and `static displayText(secondsRemaining:)` for the pill copy (`10 min left` / `42 sec left` / `Expired`). Extracted from `CheckoutViewModel` so the VM no longer manages timer task lifecycle.

### Payments package (`Payments/`)

Local SPM, sibling of `Networking/` and `DesignSystem/`. Two products:

**`PaymentsDomain`** — pure Swift, no framework imports
- Entities: `SavedCard`, `DepositOutcome`, `ThreeDSChallenge`
- Value objects: `CardToken`, `ApplePayTokenData`, `IdempotencyKey`, `CardBrand`, `PaymentMethodSelection`, `PaymentSource`, `DomainMoneyValue`
- Errors: `PaymentError` (shared), `CheckoutError` (`case payment(PaymentError)` + checkout-only `orderExpired`)
- Ports: `SavedCardRepository`, `DepositRepository`, `CardTokenizationGateway`, `ApplePayTokenizationGateway`, `PaymentSourceProvider`, `ThreeDSChallengePresenter`, `IdempotencyKeyGenerator`
- Use cases: `AddSavedCardUseCase`, `MakeDepositUseCase`, `ListSavedCardsUseCase`, `DeleteSavedCardUseCase`, `PollSavedCardVerificationUseCase`

**`PaymentsInfrastructure`** — adapters, depends on `PaymentsDomain` + `Networking` + `Card-iOS`
- Repositories: `NetworkSavedCardRepository`, `NetworkDepositRepository` (call `DefaultNetworkClient.shared` directly using `Networking/Core/Requests/SavedCards` and `Deposits` endpoints)
- Tokenization: `TapCardSwiftUIView`, `TapCardSwiftUICoordinator`, `TapCardConfigBuilder`, `TapTokenResponseDecoder`, `TapCardTokenizationGateway`, `PassKitApplePayGateway`, `ApplePayButton`, `DefaultPaymentSourceProvider`
- Reusable UI: `PayWithNewCardSheet` (Tap form + save toggle), `PaymentMethodPicker` (Apple Pay row + saved cards + Use new card)
- 3DS: `ASWebAuthThreeDSChallengePresenter`
- Configuration: `TapPaymentsConfiguration`

### Arvo wallet wiring
- `Arvo/Configuration/TapPaymentsConfig.swift` — Info.plist key resolution (`TapPublicKey`, `TapApplePayMerchantId`, `TapThreeDSCallbackScheme`)
- `Arvo/Wallet/Composition/PaymentsComposition.swift` — composition root for the use-case graph
- `Arvo/Wallet/Composition/TapCustomerProfileProvider.swift` — bridges `AuthService.currentUser` + `Profile` row → `TapCustomerProfile`
- `Arvo/Wallet/AddCardViewModel.swift` + `AddCardView.swift` — saved-card add flow
- `Arvo/Wallet/DepositViewModel.swift` — deposit flow (covers all 3 source types via `PaymentMethodSelection`)
- `Arvo/Wallet/WalletModels.swift::Card` — display-only struct (PCI scope-out: no PAN, no CVV)
- `Arvo/Wallet/WalletRepository.swift` — backed by `ListSavedCardsUseCase` / `DeleteSavedCardUseCase`
- `Arvo/Wallet/ChoosePaymentView.swift` + `PaymentMethodSheet.swift` — deposit-flow payment chooser (Wire / Apple Pay / saved cards / saved banks)
- `Arvo/Wallet/ManageCardsAndBanksView.swift` + `ManageCardsAndBanksSheet.swift` — wallet-entry management surface (SAVED BANKS + SAVED DEBIT CARDS only, no Wire / Apple Pay)
