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

### View extensions
- `View+ResizableSheet` — `.resizableSheet(isPresented:cornerRadius:showsDragIndicator:onDismiss:content:)` and `.resizableSheet(item:…)`. Drop-in replacement for `.sheet(...)` that measures content with a private PreferenceKey + GeometryReader and binds the result into `.presentationDetents([.height(...)])`. Animates as the inner content's height changes.

### Payments package (`Payments/`)

Local SPM, sibling of `Networking/` and `DesignSystem/`. Two products:

**`PaymentsDomain`** — pure Swift, no framework imports
- Entities: `SavedCard`, `DepositOutcome`, `ThreeDSChallenge`
- Value objects: `CardToken`, `ApplePayTokenData`, `IdempotencyKey`, `CardBrand`, `PaymentMethodSelection`, `PaymentSource`, `DomainMoneyValue`
- Errors: `PaymentError`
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
