# PROJECT_MAP.md — Arvo UAE iOS registry

### Button styles (DesignSystem `ButtonStyle`s)
- `SecondaryOutlineButtonStyle` — `.buttonStyle(.secondaryOutline)`. Full-width white fill, `mortar3` (#BFBFBA) 1pt border, 12pt radius, `textVeryDark` label. Plain `ButtonStyle` (composes with SwiftUI `Button`, fires reliably inside sheets — unlike `PrimaryButton`, whose internal long-press gesture swallows taps).
- `PrimaryFilledButtonStyle` — `.buttonStyle(.primaryFilled)`. Visual twin of `PrimaryButton(style: .primary)` (orange fill, white label, 12pt radius) as a plain `ButtonStyle` for the same sheet-safe reason.

### View extensions
- `View+ResizableSheet` — `.resizableSheet(isPresented:cornerRadius:showsDragIndicator:onDismiss:content:)` and `.resizableSheet(item:…)`. Drop-in replacement for `.sheet(...)` that measures content with a private PreferenceKey + GeometryReader and binds the result into `.presentationDetents([.height(...)])`. Animates as the inner content's height changes.
- `View+Refreshable` — `.nonCancellingRefreshable(action:)`. Drop-in replacement for `.refreshable` that survives the gesture-end task cancellation SwiftUI applies to `.refreshable` on a `ScrollView` (iOS 16+). Wraps the action in an unstructured `Task { … }.value` so in-flight `URLSession` requests aren't cancelled when the user lifts their finger.

### Shared helpers (`Arvo/Arvo/`)
- `Shared/ConvenienceFeeInfo.swift` — single source of truth for the Convenience Fee explanatory drawer. `enum ConvenienceFeeInfo.drawerContent` (Figma-verbatim title/body) + `ConvenienceFeeInfoButton(activeInfoDrawer:)`, a reusable ⓘ trigger (44×44pt hit area via inset `contentShape`, small layout footprint). Presented through the existing `.infoDrawer(_:)` modifier (`Properties/PropertyDetails/InfoDrawerSheet.swift`). Used wherever a "Convenience Fee" label appears: `Properties/Cart/CheckoutEntryView.swift`, `Properties/Cart/ChoosePaymentMethodView.swift`, `Wallet/DepositAmountView.swift`.
- `Helpers/AmountFormatter.swift` — `AmountFormatter.major(_ amount: Amount) -> String`. Single source for the grouped whole-major-unit money string (e.g. `5,400`); caches one `NumberFormatter`. Replaces the per-view-model `formatMajor` copies in `CheckoutViewModel` / `DepositViewModel`. Used by any VM that publishes a money display string.
- `Properties/Cart/ReservationCountdown.swift` — `@MainActor` helper owning the per-second order-reservation timer. `start(expiresAt:onTick:onExpire:)`, `cancel()`, and `static displayText(secondsRemaining:)` for the pill copy (`10 min left` / `42 sec left` / `Expired`). Extracted from `CheckoutViewModel` so the VM no longer manages timer task lifecycle.

### Payments package (`Payments/`)

---

**`PaymentsDomain`** — pure Swift, no framework imports
- Entities: `SavedCard`, `DepositOutcome`, `ThreeDSChallenge`
- Value objects: `CardToken`, `ApplePayTokenData`, `IdempotencyKey`, `CardBrand`, `PaymentMethodSelection`, `PaymentSource`, `DomainMoneyValue`
- Errors: `PaymentError` (shared), `CheckoutError` (`case payment(PaymentError)` + checkout-only `orderExpired`)
- Ports: `SavedCardRepository`, `DepositRepository`, `CardTokenizationGateway`, `ApplePayTokenizationGateway`, `PaymentSourceProvider`, `ThreeDSChallengePresenter`, `IdempotencyKeyGenerator`
- Use cases: `AddSavedCardUseCase`, `MakeDepositUseCase`, `ListSavedCardsUseCase`, `DeleteSavedCardUseCase`, `PollSavedCardVerificationUseCase`

`DesignSystem/Sources/DesignSystem/Components/`. Public SwiftUI primitives. Consumers pass configuration via `init`; nothing here owns localization or business logic.

### Buttons (8)

| Component | Path |
| --- | --- |
| `BadgeView` | `Buttons/BadgeView.swift` |
| `CircledButton` | `Buttons/CircledButton.swift` |
| `ContentButton` | `Buttons/ContentButton.swift` |
| `ControlButton` | `Buttons/ControlButton.swift` |
| `FilterButton` | `Buttons/FilterButton.swift` |
| `PrimaryButton` | `Buttons/PrimaryButton.swift` — supports an `iconName` (bundled asset) and a `systemIconName` (leading SF Symbol in the text colour, e.g. `"plus"` on the Rewards "Apply To Investment" CTA). |
| `ShowMoreButton` | `Buttons/ShowMoreButton.swift` — full-width tertiary button (Figma `bg/weak-50` fill, `stroke/soft-200` border, radius 12, Blinker SemiBold 16pt). Used in paginated lists below the visible items; sibling of `AnimatedLoader` (the in-flight indicator while the next page is fetching). |
| `ButtonComponent` | `ButtonComponent.swift` (legacy top-level) |

### Cards & Layouts (12)

| Component | Path |
| --- | --- |
| `PropertyThumbnail` | `Components/PropertyThumbnail.swift` — 64×64 rounded property photo + optional investment-strategy leaf overlay. Shared base for `PropertyThumbnailRow` and `PropertyFundingRow`. |
| `PropertyThumbnailRow` | `Components/PropertyThumbnailRow.swift` — thumbnail + name (18pt) + beds/area specs. Rewards "Related Property" card. |
| `PropertyFundingRow` | `Components/PropertyFundingRow.swift` — thumbnail + name (16pt) + `₿invested / total` funding + funding `StatusPill` (white chip, state-coloured dot). Order/investment detail Properties list (Figma `437:63228`). |
| `PropertyCard` | `PropertyCard/PropertyCard.swift` |
| `PropertyCardExample` | `PropertyCard/PropertyCardExample.swift` |
| `PropertyCardModel` | `PropertyCard/PropertyCardModel.swift` |
| `ExpandableCard` | `Cards/ExpandableCard.swift` |
| `CartItemCard` | `Cart/CartItemCard.swift` |
| `CardMessage` | `CardMessage.swift` |
| `PopupContainer` | `PopupContainer.swift` |
| `ScrollableBottomSheet` | `ScrollableBottomSheet/ScrollableBottomSheet.swift` |
| `ScrollableBottomSheetExample` | `ScrollableBottomSheet/ScrollableBottomSheetExample.swift` |
| `AdditionalInfoTabsView` | `AdditionalInfoTabsView.swift` |

### Step / Onboarding cards (4)

| Component | Path |
| --- | --- |
| `StepCard` | `StepCard/StepCard.swift` |
| `StepCardCarousel` | `StepCard/StepCardCarousel.swift` |
| `StepCardExample` | `StepCard/StepCardExample.swift` |
| `StepCardModel` | `StepCard/StepCardModel.swift` |

### Financials (4)

| Component | Path |
| --- | --- |
| `FinancialsCard` | `Financials/FinancialsCard.swift` |
| `FinancialBreakdownCard` | `Financials/FinancialBreakdownCard.swift` |
| `FinancialRowItem` | `Financials/FinancialRowItem.swift` |
| `FinancialTab` | `Financials/FinancialTab.swift` |

### Investment strategy (4)

| Component | Path |
| --- | --- |
| `InvestmentStrategyCard` | `InvestmentStrategy/InvestmentStrategyCard.swift` |
| `InvestmentStrategyDocumentItem` | `InvestmentStrategy/InvestmentStrategyDocumentItem.swift` |
| `InvestmentStrategyRowItem` | `InvestmentStrategy/InvestmentStrategyRowItem.swift` |
| `InvestmentStrategyTabContent` | `InvestmentStrategy/InvestmentStrategyTabContent.swift` |

### Investment calculator (2)

| Component | Path |
| --- | --- |
| `InvestmentCalculatorView` | `InvestmentCalculatorView.swift` |
| `InvestmentCalculatorChartView` | `InvestmentCalculatorChartView.swift` |

### Exit strategy (3)

| Component | Path |
| --- | --- |
| `ExitStrategyCard` | `ExitStrategyCard/ExitStrategyCard.swift` |
| `ExitOptionRow` | `ExitStrategyCard/ExitOptionRow.swift` |
| `ExitOptionModel` | `ExitStrategyCard/ExitOptionModel.swift` |

### Next-steps & timeline (3)

| Component | Path |
| --- | --- |
| `NextStepsCard` | `NextSteps/NextStepsCard.swift` |
| `NextStepItem` | `NextSteps/NextStepItem.swift` |
| `TimeLine` | `Timelines/TimeLine.swift` |

### Map annotations & detail popup (12)

| Component | Path |
| --- | --- |
| `PropertyAnnotationCard` | `MapAnnotations/PropertyAnnotationCard.swift` |
| `PropertyAnnotationCardView` | `MapAnnotations/PropertyAnnotationCardView.swift` (UIKit wrapper) |
| `ViewedStatusView` | `MapAnnotations/ViewedStatusView.swift` |
| `MapPropertyDetailPopup` | `MapPropertyDetailPopup/MapPropertyDetailPopup.swift` |
| `MapPropertyDetailPopupExample` | `MapPropertyDetailPopup/MapPropertyDetailPopupExample.swift` |
| `MapPropertyDetailPopupModel` | `MapPropertyDetailPopup/MapPropertyDetailPopupModel.swift` |
| `PropertyDistanceTagSection` | `MapPropertyDetailPopup/PropertyDistanceTagSection.swift` |
| `PropertyImageSection` | `MapPropertyDetailPopup/PropertyImageSection.swift` |
| `PropertyInfoSection` | `MapPropertyDetailPopup/PropertyInfoSection.swift` |
| `PropertyMetricsSection` | `MapPropertyDetailPopup/PropertyMetricsSection.swift` |
| `PropertyPriceSection` | `MapPropertyDetailPopup/PropertyPriceSection.swift` |
| `PropertySpecificationsSection` | `MapPropertyDetailPopup/PropertySpecificationsSection.swift` |
| `PropertyStatusTagsSection` | `MapPropertyDetailPopup/PropertyStatusTagsSection.swift` |

### Text input (5)

| Component | Path |
| --- | --- |
| `LoginForm` | `Text/LoginForm.swift` |
| `PhoneNumberInput` | `Text/PhoneNumberInput.swift` |
| `TextInput` | `Text/TextInput.swift` |
| `TextInputExample` | `Text/TextInputExample.swift` |
| `VerificationCodeInput` | `Text/VerificationCodeInput.swift` |

### Sliders (2)

| Component | Path |
| --- | --- |
| `Slider` | `Sliders/Slider.swift` |
| `SliderExample` | `Sliders/SliderExample.swift` |

### Documents (3)

| Component | Path |
| --- | --- |
| `DocumentRow` | `Documents/DocumentRow.swift` |
| `DocumentsDropdown` | `Documents/DocumentsDropdown.swift` |
| `DocumentTile` | `DocumentTile.swift` |

### Disclaimer & tip (3)

| Component | Path |
| --- | --- |
| `Disclaimer` | `Disclaimer/Disclaimer.swift` |
| `DisclaimerExample` | `Disclaimer/DisclaimerExample.swift` |
| `Tip` | `Tip/Tip.swift` |

### Loader, currency, chips, misc (8)

| Component | Path |
| --- | --- |
| `AnimatedLoader` | `Loader/AnimatedLoader.swift` |
| `AnimatedLoaderExample` | `Loader/AnimatedLoaderExample.swift` |
| `CurrencyText` | `CurrencyText/CurrencyText.swift` |
| `CopyButton` | `Components/CopyButton.swift` — inline `square.on.square` copy-to-clipboard icon button (pasteboard + light haptic behind a UIKit guard); optional `onCopy` for a confirmation toast. Used by wire-transfer details + order details rows. |
| `FilterChip` | `FilterChip/FilterChip.swift` |
| `LeafIcon` | `LeafIcon.swift` |
| `TabLabel` | `TabLabel.swift` |
| `StatusPill` | `Components/StatusPill.swift` — coloured rounded status label (`.warning`/`.success`/`.neutral`/`.info`/`.custom`). Optional `dotColor:` overrides just the leading dot (white-chip funding pills with a state-coloured dot); `.warning` dot uses `state/away/base #F6B51E`. |

Total component-source files: **70**.

### View extensions (2)

| Extension | Path | Purpose |
| --- | --- | --- |
| `View+ResizableSheet` | `Extensions/View+ResizableSheet.swift` | `.resizableSheet(isPresented:cornerRadius:showsDragIndicator:onDismiss:content:)` and `.resizableSheet(item:…)`. Drop-in replacement for `.sheet(...)` that measures content with a private PreferenceKey + GeometryReader and binds the result into `.presentationDetents([.height(...)])`. Animates as the inner content's height changes. |
| `View+Refreshable` | `Extensions/View+Refreshable.swift` | `.nonCancellingRefreshable(action:)`. Drop-in replacement for `.refreshable` that survives the gesture-end task cancellation SwiftUI applies to `.refreshable` on a `ScrollView` (iOS 16+). Wraps the action in an unstructured `Task { … }.value` so in-flight `URLSession` requests aren't cancelled when the user lifts their finger. See https://stackoverflow.com/q/74977787. |

---

## 2. Networking — Core stack

`Networking/Sources/Networking/Core/`. The `RequestType` protocol seam landed in commit `c0ae96e`. Public seam: do not change without consulting `Networking/AGENTS.md`.

| File | Role |
| --- | --- |
| `API.swift` | `enum API { case backendCore, supabaseEdge }` |
| `RequestType.swift` | The protocol every endpoint conforms to |
| `HTTPMethod.swift` | `enum HTTPMethod { case get, post, put, patch, delete }` |
| `AuthStrategy.swift` | `enum AuthStrategy { case none, anon, user }` |
| `RequestContext.swift` | Composes `RequestType` + `AuthStrategy` + dependencies |
| `RequestBuilder.swift` | Constructs `URLRequest` from an endpoint |
| `NetworkClient.swift` | Public client protocol (four `request(...)` overloads) |
| `DefaultNetworkClient.swift` | Concrete client (URLSession-backed) |
| `Dependencies/AuthTokenProvider.swift` | Resolves bearer / apikey at call time |
| `Dependencies/BackendConfig.swift` | Per-environment hosts |
| `Interceptors/RequestInterceptor.swift` | Middleware protocol |
| `Interceptors/SupabaseAuthInterceptor.swift` | Injects `Authorization` + `apikey` |
| `Performers/ResponsePerformer.swift` | Middleware protocol for responses |
| `Performers/LogoutOnUnauthorizedPerformer.swift` | Posts `Notification.Name.userShouldLogOut` on 401 |
| `Performers/LogoutSink.swift` | Bridges the notification to the host app |

---

## 3. Networking — Services (5)

`Networking/Sources/Networking/`. All services are `@MainActor` singletons. Consumers (Views, ViewModels) talk only through these — never `import Supabase` at a call site.

| Service | Path | Role |
| --- | --- | --- |
| `SupabaseClientManager` | `SupabaseClient.swift` | The one and only `SupabaseClient` instance |
| `AuthService` | `AuthService.swift` | Sign up / sign in / OAuth bridge / `extractErrorMessage(from:)` |
| `DatabaseService` | `DatabaseService.swift` | PostgREST CRUD wrappers |
| `PropertiesService` | `PropertiesService.swift` | Listings, filters, favourites, polygon areas |
| `EdgeFunctionsService` | `EdgeFunctionsService.swift` | Façade over the `RequestType` endpoints + legacy `invokeBackendCore` for un-migrated KYC v1 / user-prefs / countries |

Top-level namespace exposed to the app: `Networking.swift` exports `auth`, `database`, `edgeFunctions`.

---

## 4. Networking — Endpoints (21)

`Networking/Sources/Networking/Core/Requests/<Group>/<Name>Endpoint.swift`. Each conforms to `RequestType`; the matching façade method lives on `EdgeFunctionsService`. Add via `/new-endpoint <Name>`.

### Cart (4)
- `AddCartItemEndpoint`
- `ListCartItemsEndpoint`
- `DeleteCartItemEndpoint`
- `ClearCartEndpoint`

### Deposits (2)
- `CreateDepositEndpoint`
- `GetTapDepositEndpoint`

### KYC (2)
- `CreateKycEddSessionEndpoint`
- `GetKycStatusEndpoint`

### Orders (5)
- `CreateOrderEndpoint`
- `CreateCheckoutEndpoint`
- `GetOrderEndpoint`
- `ListOrdersEndpoint`
- `CancelOrderEndpoint`

### Properties (1)
- `RecordPropertyClickEndpoint`

### SavedCards (4)
- `CreateSavedCardEndpoint`
- `ListSavedCardsEndpoint`
- `GetSavedCardEndpoint`
- `DeleteSavedCardEndpoint`

### Terms (2)
- `GetCurrentTermsEndpoint`
- `AcceptTermsEndpoint`

### Wallet (1)
- `ListWalletTransactionsEndpoint`

---

## 5. Networking — Models (14 files; ≈ 60 public types)

`Networking/Sources/Networking/Models/`. Codable, immutable, one logical surface per file.

| File | Public types (selected) |
| --- | --- |
| `BackendCoreCommon.swift` | `MoneyValue`, `ExchangedMoneyValue`, `PositiveAedMoneyValue` (typealias), `PositiveWholeAedMoneyValue` (typealias), `DepositPaymentSource`, `CheckoutPaymentSource`, `PspInstructionsDto`, `WireInstructionsDto` |
| `CartItem.swift` | `AddCartItemRequest`, `InvestmentPropertySummaryDto`, `InvestmentFundingDto`, `InvestmentEligibilityDto`, `CartItemDetailedDto` |
| `Deposits.swift` | `CreateDepositRequest`, `CreateDepositResponse`, `TapDepositDto` |
| `Favorite.swift` | `Favorite` |
| `Order.swift` | `CreateOrderRequest`, `CreateCheckoutRequest`, `CreateCheckoutResponse`, `PaymentDto`, `InvestmentDetailedDto`, `OrderDetailedDto` |
| `Profile.swift` | `Profile`, `KYCState`, `KYCStatus` |
| `PropertiesAPIResponse.swift` | `PropertiesListResponse`, `PropertyCardAPI`, `PropertyBadges`, `PropertyCardCustomBadge`, `PropertyCardBadgeData`, `PropertySpecs`, `PropertyCoords`, `PropertyMetrics` |
| `Property.swift` | `Property`, `PropertyStatus`, `PropertyClassification`, `PropertyImage`, `PropertyLocation`, `PropertyLocationExtent` |
| `PropertyDetailsAPIResponse.swift` | `PropertyDetailsAPI`, `PropertyDescriptions`, `PropertyMediaDetails`, `PropertyLocationDetails`, `PropertyLocationExtentPoint`, `PropertyFundingDetails`, `PropertyTimeline`, `PropertyTimelineEvent` |
| `PropertyInvestmentResponse.swift` | `PropertyInvestmentResponse`, `YourShareData` |
| `SavedCard.swift` | `SaveCardRequest`, `TapSavedCardDto` |
| `Terms.swift` | `TermsResponse`, `AcceptTermsResponse` |
| `Wallet.swift` | `Wallet`, `Investment`, `InvestmentStatus`, `LedgerTransaction`, `TransactionType`, `TransactionStatus`, `DepositIntent`, `DepositMethod` |
| `WalletTransactionDto.swift` | `WalletTransactionDto`, `GetWalletTransactionsResponse`, `BackendTransactionType`, `BackendTransactionState`, `WalletTransactionUserDirection` |

---

## 6. Payments — local SPM + Arvo wiring

Local SPM at `Payments/`, sibling of `Networking/` and `DesignSystem/`. Two products: pure-Swift domain layer and a UIKit/Tap-bound infrastructure layer. The composition root and view-models live in the Arvo app target.

### `PaymentsDomain` — pure Swift, no framework imports

| Category | Types |
| --- | --- |
| Entities | `SavedCard`, `DepositOutcome`, `ThreeDSChallenge` |
| Value objects | `CardToken`, `ApplePayTokenData`, `IdempotencyKey`, `CardBrand`, `PaymentMethodSelection`, `PaymentSource`, `DomainMoneyValue` |
| Errors | `PaymentError` |
| Ports | `SavedCardRepository`, `DepositRepository`, `CardTokenizationGateway`, `ApplePayTokenizationGateway`, `PaymentSourceProvider`, `ThreeDSChallengePresenter`, `IdempotencyKeyGenerator` |
| Use cases | `AddSavedCardUseCase`, `MakeDepositUseCase`, `ListSavedCardsUseCase`, `DeleteSavedCardUseCase`, `PollSavedCardVerificationUseCase` |

### `PaymentsInfrastructure` — adapters

Depends on `PaymentsDomain` + `Networking` + `Card-iOS`.

| Category | Types |
| --- | --- |
| Repositories | `NetworkSavedCardRepository`, `NetworkDepositRepository` (call `DefaultNetworkClient.shared` directly using `Networking/Core/Requests/SavedCards` and `Deposits` endpoints) |
| Tokenization | `TapCardSwiftUIView`, `TapCardSwiftUICoordinator`, `TapCardConfigBuilder`, `TapTokenResponseDecoder`, `TapCardTokenizationGateway`, `PassKitApplePayGateway`, `ApplePayButton`, `DefaultPaymentSourceProvider` |
| Reusable UI | `PayWithNewCardSheet` (Tap form + save toggle), `PaymentMethodPicker` (Apple Pay row + saved cards + Use new card) |
| 3DS | `ASWebAuthThreeDSChallengePresenter` |
| Configuration | `TapPaymentsConfiguration` |

### Arvo wallet wiring (in `Arvo/Arvo/`)

| File | Role |
| --- | --- |
| `Configuration/TapPaymentsConfig.swift` | Info.plist key resolution (`TapPublicKey`, `TapApplePayMerchantId`, `TapThreeDSCallbackScheme`) |
| `Wallet/Composition/PaymentsComposition.swift` | Composition root for the use-case graph |
| `Wallet/Composition/TapCustomerProfileProvider.swift` | Bridges `AuthService.currentUser` + `Profile` row → `TapCustomerProfile` |
| `Wallet/AddCardViewModel.swift` + `AddCardView.swift` | Saved-card add flow |
| `Wallet/DepositViewModel.swift` | Deposit flow (covers all 3 source types via `PaymentMethodSelection`) |
| `Wallet/WalletModels.swift::Card` | Display-only struct (PCI scope-out: no PAN, no CVV) |
| `Wallet/WalletRepository.swift` | Backed by `ListSavedCardsUseCase` / `DeleteSavedCardUseCase` |
| `Wallet/ChoosePaymentView.swift` + `PaymentMethodSheet.swift` | Deposit-flow payment chooser (Wire / Apple Pay / saved cards / saved banks) |
| `Wallet/ManageCardsAndBanksView.swift` + `ManageCardsAndBanksSheet.swift` | Wallet-entry management surface (SAVED BANKS + SAVED DEBIT CARDS only, no Wire / Apple Pay) |

### Wallet transactions (Clean Architecture, NetworkClient-only — no EdgeFunctionsService)

| File | Role |
| --- | --- |
| `Payments/Sources/PaymentsDomain/Entities/WalletTransaction.swift` | Domain entity (+ `visualCategory`) |
| `Payments/Sources/PaymentsDomain/ValueObjects/WalletTransaction{Type,Status,Direction,VisualCategory,Page}.swift` | Value objects; enums degrade to `.unknown(raw)`; `WalletTransactionPage` is the paginated first-class collection (`hasMore`) |
| `Payments/Sources/PaymentsDomain/Ports/WalletTransactionRepository.swift` | `list(limit:page:)` port |
| `Payments/Sources/PaymentsDomain/UseCases/ListWalletTransactionsUseCase.swift` | Protocol + `Default…` |
| `Payments/Sources/PaymentsInfrastructure/Repositories/NetworkWalletTransactionRepository.swift` + `WalletTransactionMapper.swift` | `NetworkClient` adapter for `GET /api/v1/wallet/transactions` |
| `Arvo/Wallet/Composition/PaymentsComposition.swift::listWalletTransactionsUseCase()` | Wiring |
| `Arvo/Wallet/WalletViewModel.swift` + `WalletViewModelProtocol.swift` | Paginated activity (page size 6, `Show More` button via `hasMoreTransactions`, dedupe, refresh); balance/rewards are placeholders |
| `Arvo/Wallet/WalletTransactionPresentation.swift` | Domain `WalletTransaction` → app `Transaction` |
| `Arvo/Wallet/WalletModels.swift::Transaction` | Identity is the backend id; `TransactionStatus`/`TransactionType` carry badge/chip styling |
| `Arvo/Wallet/WalletView.swift` | Redesigned wallet page (balance card, Earn Rewards banner, Activity list, empty + KYC-required states) |
| `DesignSystem/Components/Wallet/WalletTransactionCard.swift` + `TransactionStatusBadge.swift` | Presentation-only row card + status pill |

---

## 6a. Common — shared primitives (dynamic SPM)

`Common/` SPM with three **dynamic** library products consumed by every feature package — eliminates duplicate `Amount` / `MoneyValue` definitions and gives every module one logging entry point. Each product is `type: .dynamic` and is embedded in the Arvo target (Embed & Sign) so the symbols load once rather than duplicating across the static feature frameworks — when adding a new Common product, wire all six pbxproj references the same way the existing ones are (see `Common/Package.swift` header).

| File | Role |
| --- | --- |
| `Common/Sources/CommonDomain/Amount.swift` | Canonical money value — `minorUnits: Int64`, `currency: String`, `.zero`, `majorUnitsValue`, `decimalPlaces`. Consumed by `PaymentsDomain`, `RewardsDomain`, `DesignSystem`, and every Arvo source file that talks about money. |
| `Common/Sources/CommonDomain/AmountFormatter.swift` | Single source of truth for money number strings — `major(_:)` (whole units) and `grouped(majorUnits:)` (up to 2 decimals). Pins commas for thousands, a dot for decimals, no spaces. `CurrencyText` and the Arvo wallet / checkout view models route through it. |
| `Common/Sources/CommonDomain/DisplayDateFormatter.swift` | Single source of truth for the app's `MMM d, yyyy` display date (e.g. `May 28, 2026`). Instance type (`DisplayDateFormatter().string(from:)`) pinned to `en_US_POSIX`. Held once by each projection mapper (`RewardActivityViewItemMapper`, `RewardDetailViewItemMapper`, `OrderInvestmentDetailPresentationMapper`) so the date config isn't duplicated. |
| `Common/Sources/CommonDTO/MoneyValue.swift` | Wire-format DTOs `MoneyValue` / `ExchangedMoneyValue` / `PositiveAedMoneyValue` / `PositiveWholeAedMoneyValue`. Consumed by `Networking`, `PaymentsInfrastructure`, and `RewardsInfrastructure`. |
| `Common/Sources/CommonLogging/AppLog.swift` | **The project logger. Use this instead of `print(...)` in all new code.** `os.Logger` façade scoped by category: `AppLog(category: "3DS")`. `.debug` / `.trace` are `#if DEBUG` (compiled out of release); `.info` / `.notice` / `.warning` / `.error` always emit and redact interpolated values (`privacy: .private`) by default. |

Mapping is now a one-liner: `Amount(minorUnits: dto.minorAmount, currency: dto.currency)`.

### Logging convention (applies to all new code)

- **Do not call `print(...)` for diagnostics.** Raw `print` lands in the unified log as a *public* string (visible via Console.app, sysdiagnose, crash reports) and ships to release builds. Use `AppLog` from `CommonLogging`.
- Hold a logger per type/file: `private let log = AppLog(category: "Network")` (or a file-private `let` for free functions). Pick a short, stable category name.
- Verbose / step-by-step diagnostics → `log.debug(...)` (auto-stripped from release). Failures worth keeping in production → `log.error(...)` / `log.warning(...)`.
- Never interpolate secrets/PII/URLs-with-query-params into an always-emitted level without marking them `.private` (the default) — only mark a value `.public` when you are certain it is safe in a shipped log.
- Pre-existing raw `print` sites (OnboardingViewModel, AuthService, the Maps managers, etc.) are scheduled for migration — don't add new ones; prefer routing through `AppLog` whenever you're already editing one of those files.

---

## 6b. Rewards — local SPM + Arvo wiring (Clean Architecture)

`Rewards/` SPM mirrors the Payments shape: pure-Swift `RewardsDomain` + `NetworkClient`-backed `RewardsInfrastructure`, composition root in the Arvo target. Backed by three real endpoints — `GET /rewards/me` (snapshot: balance + next milestones + active referral code), `GET /rewards/transactions` (activity), and `GET /rewards/milestones` (full milestones grid).

### `RewardsDomain` — pure Swift (depends on `CommonDomain`)

| Category | Types |
| --- | --- |
| Entities | `RewardsSnapshot(amount: Amount, nextMilestones: [Milestone], referralCode: ReferralCode?)` (one bundle from `/rewards/me`), `Milestone(id, category, tier, title, progress, rewardAmount, status)`, `RewardActivity(id: String, kind, title, occurredAt, amount, status)`, `ReferralCode(id, value, isActive)` |
| Value objects | `MilestoneCategory.{propertyCount, referrals, capitalTier}` (`init?(backendRaw:)` maps `PROPERTIES_INVESTED` / `REFERRALS` / `CASH_INVESTED`, plus `stableSeed` for identity synthesis), `MilestoneTier.{tier1…tier4}` (`displayName`), `MilestoneProgress(current, target, unit)` (computed `ratio`, `isCompleted`) with nested `MilestoneProgressUnit.{count, currency}`, `MilestoneStatus.{locked, inProgress, completed}`, `MilestoneCollection` (3-bucket first-class collection — `propertyCount`/`referrals`/`capitalTier` arrays), `RewardActivityKind.{earned, refunded, investmentApplied}`, `RewardActivityStatus.{pending, completed, refunded, funded}`, `RewardActivityPage` (paginated; `hasMore`, `isEmpty`) |
| Ports | `RewardsSnapshotRepository.snapshot()`, `RewardsActivityRepository.list(limit:page:)`, `MilestonesRepository.listMilestones()` |
| Use cases | `GetRewardsSnapshotUseCase`, `ListRewardsActivityUseCase`, `ListMilestonesUseCase` (each with a `Default…` impl) |

### `RewardsInfrastructure` — adapters (depends on `RewardsDomain` + `CommonDomain` + `CommonDTO` + `Networking`)

| Category | Types |
| --- | --- |
| Data source | `RewardsDataSource` protocol (`getMyRewards()`, `getRewardTransactions(limit:page:)`, `getMilestones()`) + `EdgeFunctionsRewardsDataSource` default impl wrapping `EdgeFunctionsService.shared` via its `init(edgeFunctions:)` default expression. |
| Mappers | `MoneyValueMapper.swift` (`Amount(_ money: MoneyValue)` direct field copy), `RewardsActivityItemMapper.swift` (one row of the merged activity feed), `MilestoneMapper.swift` (DTO → domain `Milestone`; uses `MilestoneIdentitySynthesizer` for the id), `RewardsSnapshotMapper.swift` (bundles balance + next milestones + first `ACTIVE` referral code from `/rewards/me`) |
| Network repositories | `NetworkRewardsSnapshotRepository` (one `/rewards/me` call → full snapshot), `NetworkRewardsActivityRepository` (backend-paginated `/rewards/transactions`), `NetworkMilestonesRepository` (`/rewards/milestones`) |
| Identity | `MilestoneIdentitySynthesizer.swift` — SHA-256-based v5 UUID seeded by `(category.stableSeed, tier)`. Deterministic so SwiftUI list identity survives across snapshot refreshes. |
| Mocks | `MockRewardsSnapshotRepository` (in-memory snapshot for previews/tests), `MockRewardsActivityRepository` (in-memory paginated activity fixture) |

### Arvo rewards wiring (in `Arvo/Arvo/Rewards/`)

| File | Role |
| --- | --- |
| `Rewards/Composition/RewardsComposition.swift` | `@MainActor` singleton; wires the three network repos through one `RewardsDataSource`; exposes one factory method per use case |
| `Rewards/RewardsViewModel.swift` + `RewardsViewModelProtocol.swift` | Two-init pattern (full DI + convenience with `.shared` defaults). Parallel `async let` fetches (snapshot, milestones, activity); backend-paginated activity; "How To Earn" sheet state. Navigation is injected as a single `onAction: (RewardsAction) -> Void` handler — `tappedApplyToInvestment()` emits `.applyToInvestment`, `tappedActivity(item:)` emits `.selectInvestment(orderId:investmentId:)`; the composition root (`WalletView`) performs the tab switch / `path.append`. Holds `RewardActivityViewItemMapper` + `RewardDetailViewItemMapper` instances for projection. Injected via `RewardsView.init(viewModel: @autoclosure …)` |
| `Rewards/RewardActivityViewItem.swift` | Data struct + `RewardActivityViewItemMapper` (instance) mapping domain `RewardActivity` → display title / date / amount / `StatusPill.Style`. Date via shared `DisplayDateFormatter` |
| `Rewards/RewardDetailViewItem.swift` | Data struct + `RewardDetailViewItemMapper` (instance) projecting a `RewardActivity` into the detail-sheet model (balance row, milestone text, footer note, related property). Date via shared `DisplayDateFormatter` |
| `Rewards/RewardsView.swift` | Top-level screen — header, balance card, referral banner, optional `Next Milestone` carousel (verified only), Activity / Milestones segmented tabs, FAQ, T&Cs. KYC-unverified users only see balance + banner + FAQ + terms |
| `Rewards/Components/RewardsBalanceSection.swift` | Balance + KYC-gated CTA pair + lock disclaimer (verified + balance > 0) |
| `Rewards/Components/ReferralCodeBanner.swift` | Gradient banner; uses `CopyableCodeChip`; amount strings routed through `AmountFormatter` |
| `Rewards/Components/MilestonePresentation.swift` | Stateless instance `struct` mapping `Milestone → ProgressMilestoneCard.Model` (title/tier/subline/reward copy + badge image). Held as a `private let` by `MilestonesGrid` / `NextMilestoneCarousel` |
| `Rewards/Components/NextMilestoneCarousel.swift` | Horizontal `SectionedHorizontalCarousel` of upcoming milestones |
| `Rewards/Components/MilestonesGrid.swift` | Three vertical sections (property count / referrals / capital tiers), each a horizontal `SectionedHorizontalCarousel` of `ProgressMilestoneCard` |
| `Rewards/Components/RewardActivityList.swift` | Activity rows + `ShowMoreButton` (loading-aware variant) |
| `Rewards/Components/RewardsFAQSection.swift` | Wraps DesignSystem `FAQAccordion` with localized rewards questions |
| `Rewards/Components/HowToEarnSheet.swift` | Wraps DesignSystem `IconStepListSheet` for the verify → invest → invite onboarding sheet |

### Reusable DesignSystem components added by this feature

| File | Reused later by |
| --- | --- |
| `DesignSystem/Components/StatusPill.swift` | Wallet activity, Order details, Portfolio chips |
| `DesignSystem/Components/ProgressMilestoneCard.swift` | Onboarding "complete profile" tiles, future Achievements |
| `DesignSystem/Components/IconStepListSheet.swift` | Future "What is KYC?" / "How fractional ownership works" sheets |
| `DesignSystem/Components/CopyableCodeChip.swift` | Future share / invite flows, transaction reference IDs |
| `DesignSystem/Components/FAQAccordion.swift` | Wallet, Properties, future help-centre pages |
| `DesignSystem/Components/Buttons/ShowMoreButton.swift` | Wallet activity (could be retro-fitted), Properties lists |
| `DesignSystem/Components/SectionedHorizontalCarousel.swift` | Properties "Featured", Portfolio "Top performers" |

### App-wide Toast mechanism

Lives in `DesignSystem/Sources/DesignSystem/Components/Toast/` so any module can dispatch through it.

| File | Role |
| --- | --- |
| `Toast.swift` | Value type. `Style` enum — `.success`, `.failure`, `.info`. Factory helpers `.success(title:message:)`, `.failure(title:message:)`, `.info(message:)`. Title is optional (read for card styles, ignored for `.info`). Carries `duration` (default 5s for cards, 3s for info). |
| `ToastPresenter.swift` | `@MainActor ObservableObject` with `static let shared`. `@Published private(set) var current: Toast?`. `show(_:)` cancels the prior auto-dismiss task and starts a new one keyed to the toast id (replacing in-flight toasts cleanly). `dismiss()` clears. |
| `ToastView.swift` | Presentational. `.success` / `.failure` render a white card matched to the onboarding `VerificationToastView` anatomy — 44×44 RoundedRectangle icon tile (pastel `successLighter` / `warningLighter` fill, `successDark` / `warningBase` glyph), `blinkerSemiBold(18)` title / `blinker(14)` message in `sand2` / `sand4`, five-layer soft shadow, xmark dismiss button. `.info` renders the dark capsule (Blinker semibold 14 white on `textVeryDarkGray`). |
| `View+ToastOverlay.swift` | `.toastOverlay(presenter:)` view modifier. Bottom-aligned overlay; transition is `.move(edge: .bottom).combined(with: .opacity)`; the modifier wires `onDismiss` to `presenter.dismiss()`. Installed once at `TabsHolderView`. |

**App-side wiring**

- `TabsHolderView` hosts the overlay (`.toastOverlay(presenter: ToastPresenter.shared)`) once, above all tabs — it sits alongside, not on top of, the KYC `VerificationToastView` overlay (which keeps its 60pt bottom offset to avoid collision).
- View-models with their own outcomes fire toasts themselves: `AddCardViewModel` and `RewardsViewModel` take `ToastPresenter` via init (default `.shared`) and call `show(_:)` directly. Sheets stay agnostic — their callbacks signal "dismiss me", and the upstream view or VM decides whether to show a toast.
- `WalletView` keeps the bank-added toast at view level because `AddBankAccountView` has no VM; everything else flows through the shared presenter.
- New color tokens added in `Color+DesignSystem.swift`: `successDark`, `warningBase`, `warningLighter`, `sand4` — lifted from the local `KYCColors` enum so the toast can reach them through DesignSystem.

**Specialised toasts left out of the unification** (both have action buttons and per-type copy/state beyond what the simple Toast primitive covers):

- `Arvo/Helpers/VerificationToastView.swift` + `VerificationBannerManager` — KYC-specific, multiple types, action buttons.
- `Arvo/Portfolio/WithdrawSuccessToast.swift` — inline amount + "Go to Wallet" button.

### Networking additions

`Networking/Sources/Networking/Core/Requests/Rewards/`: `GetMyRewardsEndpoint.swift` (`GET /rewards/me`), `GetRewardTransactionsEndpoint.swift` (`GET /rewards/transactions`), `GetRewardsMilestonesEndpoint.swift` (`GET /rewards/milestones`). Existing `RedeemReferralCodeEndpoint.swift` is unchanged.

DTOs in `Networking/Sources/Networking/Models/Rewards/`: `RewardsMeResponse.swift` (with nested `RewardsExpirySummaryResponse`, `ReferralCodeResponse`, `ReferralRewardSummaryResponse`, `ReferralCodeState` — now also carries `nextMilestones`), `RewardsActivityResponse.swift` (paginated envelope + `RewardsActivityItemResponse` row with `RewardsActivityItemKind` and `RewardsActivityItemStatus` enums — backend pre-merges grants and rewards-consuming investments), `RewardsMilestonesResponse.swift` (full milestones grid response, wraps `MilestoneCategoryGroup`), `MilestoneProgressResponse.swift` (per-milestone progress payload nested into snapshot + milestones; defines the `AchievementCategory` enum).

Façade methods on `EdgeFunctionsService`: `getMyRewards()` (snapshot — balance + active referral code + `nextMilestones`), `getRewardTransactions(limit:page:) → RewardsActivityResponse`, `getMilestones() → RewardsMilestonesResponse` (added next to the pre-existing `redeemReferralCode(_:)`).

---

## 7. Arvo app — lifecycle & root

| File | Role |
| --- | --- |
| `Arvo/Arvo/ArvoApp.swift` | `@main`. Bootstraps `MapTilerConfig.configure()`, `GoogleSignInHelper.shared.configure()`. Handles deep links. |
| `Arvo/Arvo/AppRootView.swift` | Root SwiftUI scene coordinator |
| `Arvo/Arvo/Navigation/TabsHolderView.swift` | Tab container; the only place that knows about tab membership |

---

## 8. Navigation — four enums (21 destinations)

`Arvo/Arvo/Navigation/NavigationPaths.swift`. Every routable destination is a case here; never inline a routing decision in a view.

### `PropertiesNavigation` (2 cases)
- `propertyDetails(propertyCard: PropertyCardModel)`
- `cart`

### `WalletNavigation` (7 cases)
- `transactionDetails(transaction: Transaction)`
- `choosePaymentMethod`
- `addCard`
- `addBank`
- `depositFunds`
- `cart`
- `rewards` → renders the redesigned `RewardsView` (Clean Architecture; see §6b)

### `PortfolioNavigation` (4 cases)
- `calculator`
- `chart`
- `pendingInvestmentDetail`
- `investmentDetail(investment: PortfolioInvestment)`

### `AccountNavigation` (8 cases)
- `logIn`
- `signUp`
- `forgotPassword`
- `codeConfirmation`
- `processing`
- `termsAndConditions`
- `testCountryPicker`
- `currencySelection`

Total navigation destinations: **21**.

---

## 9. Managers & singletons (8)

`@MainActor` singletons for cross-cutting concerns. New managers require explicit user approval (`Arvo/AGENTS.md`).

| Manager | Path | Role |
| --- | --- | --- |
| `OnboardingManager` | `Onboarding/OnboardingManager.swift` | 24-step onboarding state machine |
| `CartManager` | `Properties/Managers/CartManager.swift` | Local cart cache + sync to `EdgeFunctionsService` |
| `MapTilerManager` | `Properties/Maps/MapTilerManager.swift` | Map lifecycle; `@preconcurrency import MapTilerSDK` |
| `ClusterManager` | `Properties/Maps/` | Property-pin clustering (separate from MapTilerManager for testability) |
| `VerificationBannerManager` | `Helpers/VerificationBannerManager.swift` | Observes KYC state for the persistent banner |
| `ViewedPropertiesManager` | `Utilities/ViewedPropertiesManager.swift` | Local set of seen property IDs |
| `DebugManager` | `Helpers/DebugManager.swift` | Build-flag driven debug overlays |
| `GoogleSignInHelper` | `Helpers/GoogleSignInHelper.swift` | Google OIDC wrapper (singleton, not strictly a "Manager") |

Also under `Helpers/`: `ConfettiAnimation.swift` (animation helper, not a singleton-backed manager).

---

## 10. Configuration

`Arvo/Arvo/Configuration/`.

| File | Role |
| --- | --- |
| `FeatureFlags.swift` | `FeatureFlags.shared`. Today essentially empty (one TODO comment about MapTiler being the sole provider). Add a flag here, then read it through the namespace — never `Bundle.main.infoDictionary` directly at a call site. |
| `MapTilerConfig.swift` | API key resolution (env → Info.plist → literal fallback), style URL builders, tile URL builders, geocoding + static-maps helpers. `configure()` is called from `ArvoApp.init`. |

**Known pre-existing item:** `MapTilerConfig.apiKey` carries a 20-character literal fallback. `.gitleaks.toml`'s `maptiler-api-key` rule targets the 32-character format and so does not catch this older format; the Phase-8 security pass should consider tightening either the gitleaks rule or the resolution path (Info.plist-only for Release builds).

---

## 11. Feature roots under `Arvo/Arvo/`

```
Accounts/         ─ account screens
Configuration/    ─ FeatureFlags, MapTilerConfig
Extensions/       ─ Foundation / SwiftUI / UIKit extensions
Helpers/          ─ ConfettiAnimation, DebugManager, GoogleSignInHelper, VerificationBannerManager
Navigation/       ─ NavigationPaths, TabsHolderView
Onboarding/       ─ 24-step flow + per-step views + OnboardingManager + OnboardingViewModel
                  └ Steps/  (≈ 26 *.swift files)
                  └ Components/
Portfolio/        ─ portfolio listing + investment detail + calculator
Properties/       ─ listings, detail, map, cart, filter
                  ├ Models/  Services/  Managers/  Maps/  Cart/
Rewards/          ─ rewards screen
SupportingFiles/  ─ Assets.xcassets, Info.plist, *.lproj/Localizable.strings
Utilities/        ─ ViewedPropertiesManager + small helpers
Wallet/           ─ payment methods, deposits, transactions

temp_scan/        ─ scratch directory; treat as deletable. Confirm safe to remove in a separate task.
```

---

## 12. Localization keys — en.lproj (19 keys, only shipping locale)

`Arvo/Arvo/SupportingFiles/en.lproj/Localizable.strings`. **The project is English-only.** Earlier locales (ar, de, es, pl, uk) were removed from `knownRegions` in the Xcode project; the directories are deleted. The pre-edit hook (`.claude/hooks/pre-edit.sh`) + `scripts/localize-audit.sh` still enforce that the configured locale set stays in parity (today: trivially en-with-itself). Add via `localization-agent` — re-adding a locale is one variable change (`ARVO_LOCALIZE_LANGS`).

### Tab labels (6)
- `app_title`
- `properties_tab`
- `wallet_tab`
- `portfolio_tab`
- `rewards_tab`
- `account_tab`

### Filter button labels (4)
- `filter_high_yield`
- `filter_capital_appreciation`
- `filter_balanced`
- `filter_clear_all`

### Primary button labels (5)
- `primary_button_continue`
- `primary_button_cancel`
- `primary_button_save`
- `primary_button_delete`
- `primary_button_confirm`

### Primary button preview labels (2)
- `primary_button_mint`
- `primary_button_portfolio`

### Filter button preview labels (2)
- `filter_preview_not_active`
- `filter_preview_active`

### Parity status (current)

| lproj | Status | Keys |
| --- | --- | --- |
| `en` | only shipping locale | 19 |

`scripts/localize-audit.sh` is green. `knownRegions` in `Arvo/Arvo.xcodeproj/project.pbxproj` now lists `en` and `Base` only (plus the historical `"en 2"` placeholder that was already there).

---

## 13. Phase status snapshot

Cross-cutting items the audit / orchestrator subagents are expected to see today. Not bugs to fix in this rewrite — context so future runs know what is pre-existing vs newly introduced.

- **Build:** green via `scripts/build.sh` (xcodebuild against iOS Simulator). Workspace pin is the source of truth; `Networking/Package.resolved` may drift on standalone `swift build` and is treated as advisory.
- **Tests:** no `Tests/` target wired for any of the three modules yet. `scripts/test.sh` returns green by skip.
- **Supabase SDK:** workspace pins 2.33.1; `Networking/Package.resolved` resolves 2.36.0; CLAUDE.md §6 mentions 2.36.0. `dependency-auditor` will flag the drift.
- **Swift language mode:** Swift 5; the build emits `main actor-isolated static property` warnings on `Networking.swift` and `AuthTokenProvider.swift` against `AuthService.shared` / `DatabaseService.shared` / `EdgeFunctionsService.shared`. These become errors when Phase 8 enables `SWIFT_STRICT_CONCURRENCY = complete`.
- **Localization:** English only. `ar/de/es/pl/uk` lproj directories and `knownRegions` entries were removed after scope was narrowed. Toolchain (localization-agent, pre-edit hook, scripts/localize-audit.sh) stays in place; re-adding a locale is one variable change (`ARVO_LOCALIZE_LANGS`).
- **`Arvo/Arvo/temp_scan/`** looks like leftover scratch; confirm safe to delete in a separate task.
- **`MapTilerConfig.apiKey`** literal fallback is in source (20 chars; doesn't trip current `.gitleaks.toml` rule which targets 32-char keys). Consider Info.plist-only resolution for Release builds.

---

## 14. Adding to this map

When you add a Component / Model / Service / Endpoint / NavigationPath case / Manager / FeatureFlag / localization key, update the matching section above in the same change. CLAUDE.md §12 ("Documentation-as-Code") makes the registry update a hard requirement; missing entries cause future `/prepare` runs to "discover" things that already exist, leading to duplication. The `/audit-deps` and `/audit-security` skills cross-reference this file for their `info`-severity baselines.
