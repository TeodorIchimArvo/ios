# CLAUDE.md — Arvo UAE iOS

## 1. Project Identity

Arvo is a real-estate fractional investment platform for the UAE market. iOS 17+, SwiftUI, Swift 5.9.

Three modules:
- **Arvo** — main app target (Xcode project)
- **Networking** — local Swift package, Supabase SDK wrapper
- **DesignSystem** — local Swift package, shared UI components

Backend is Supabase: Auth, PostgREST database, Edge Functions, Storage, Realtime subscriptions.

Localized in 6 languages: English, Arabic, German, Spanish, Polish, Ukrainian.

Third-party integrations: MapTiler (maps + clustering), Google Sign-In (OAuth), Idensic/SumSub (KYC identity verification).

---

## 2. Architecture

### Current state

The codebase uses **MVVM + Service Layer + Manager pattern**:
- ViewModels are protocol-based (`PropertiesViewModelProtocol`, `PropertyDetailViewModelProtocol`) with `@Published` properties.
- Services in the Networking package are `@MainActor` singletons (`AuthService`, `DatabaseService`, `PropertiesService`, `EdgeFunctionsService`).
- Managers handle cross-cutting concerns (`OnboardingManager`, `CartManager`, `MapTilerManager`, `ClusterManager`, `VerificationBannerManager`).
- DI is primarily via `EnvironmentObject` and singleton access.
- Navigation uses `NavigationPath` with a `TabsHolderView` root.

### Target standards for new code

Apply these principles when writing **new** code or refactoring existing code:

- **Clean Architecture**: Domain layer (pure business logic, no frameworks) → Application layer (use cases) → Interface Adapters → Infrastructure. Dependencies point inward only.
- **DDD tactical patterns**: Entities (identity-based), Value Objects (immutable, attribute-based), Aggregates (consistency boundaries), Domain Events, Repository abstractions.
- **Constructor injection** over singletons. Define dependencies as protocols, inject via init.
- **Object Calisthenics** (see Section 5).

Do not refactor existing working code to these patterns unless explicitly asked. Apply them to new code.

---

## 3. Project Structure

```
Arvo-UAE-iOS/
├── Arvo/
│   └── Arvo/
│       ├── ArvoApp.swift              # App entry point
│       ├── AppRootView.swift          # Root view coordinator
│       ├── Navigation/               # NavigationPaths, TabsHolderView
│       ├── Properties/               # Browse + detail + map + cart
│       │   ├── Models/
│       │   ├── Services/
│       │   ├── Managers/
│       │   ├── Maps/                 # MapTiler integration (18 files)
│       │   └── Cart/
│       ├── Portfolio/                # Investment portfolio
│       ├── Onboarding/              # 24-step onboarding flow
│       │   ├── Steps/               # Individual step views
│       │   └── Components/
│       ├── Wallet/                   # Payment, deposits, transactions
│       ├── Rewards/
│       ├── Accounts/
│       ├── Configuration/           # FeatureFlags, MapTilerConfig
│       ├── Extensions/
│       ├── Helpers/
│       ├── Utilities/
│       └── SupportingFiles/         # Assets, localization, Info.plist
├── DesignSystem/                    # SPM package
│   └── Sources/DesignSystem/
│       ├── Components/              # Buttons, Cards, Text, Sliders, etc.
│       ├── Extensions/
│       ├── Helpers/
│       ├── Models/
│       └── Resources/Fonts/         # Blinker font family
├── Networking/                      # SPM package
│   └── Sources/Networking/
│       ├── SupabaseClient.swift
│       ├── AuthService.swift
│       ├── DatabaseService.swift
│       ├── PropertiesService.swift
│       ├── EdgeFunctionsService.swift
│       └── Models/
```

**File placement rules:**
- New features go in their own directory under `Arvo/Arvo/` with Views, ViewModels, and Models grouped together.
- Reusable UI components go in `DesignSystem/Sources/DesignSystem/Components/`.
- API models and service methods go in `Networking/Sources/Networking/`.
- One primary type per file. Filename matches the type name.

---

## 4. Swift Coding Standards

### Naming
- Follow Apple API Design Guidelines. camelCase for variables/functions, UpperCamelCase for types.
- No abbreviations unless universally understood. Full, descriptive names.
- Booleans: prefix with `is`, `has`, `should`.
- Use cases: `VerbNounUseCase` (e.g., `CreateOrderUseCase`).
- Protocols: nouns or adjectives (`UserRepository`, `Authenticatable`).
- Extensions: `TypeName+Feature.swift` (e.g., `String+Validation.swift`).

### Code organization
Use MARK comments to section files:
```swift
// MARK: - Properties
// MARK: - Lifecycle Methods
// MARK: - Public Methods
// MARK: - Private Methods
// MARK: - Protocol Conformance
```
Use extensions to separate protocol conformances into distinct blocks.

### Optionals
- Never force-unwrap (`!`) outside of tests. Use `guard let`, `if let`, `??`, or optional chaining.
- Prefer `guard let` for early exits.

### Error handling
- Define typed error enums conforming to `Error` (and `LocalizedError` when user-facing).
- Use `throws` / `do-catch` for synchronous errors.
- Use `Result<Success, Failure>` when callbacks are needed.
- Fail early and explicitly. Prefer throwing specific errors over returning optionals for failure cases.

### Concurrency
- Use `async/await` for all asynchronous work. No completion handlers in new code.
- Annotate ViewModels and services with `@MainActor` when they publish UI state.
- Use `@Published` properties in ObservableObject ViewModels.
- Use `Task { }` to bridge from synchronous to async contexts in views.

### Memory management
- Use `[weak self]` in closures that capture `self` and outlive the current scope.
- Use `weak` for delegate references.
- Never use `unowned` unless you can prove the reference outlives the closure.

### Protocols
- Favor protocol composition over inheritance.
- Provide default implementations via protocol extensions where it reduces duplication.
- Design APIs against protocol types, not concrete classes.

### Dependency injection
- **Never reference `Foo.shared` inside a type's body.** Singletons and other shared instances must come in through the constructor. A type's methods, computed properties, and lazy property initializers must not contain `PaymentsComposition.shared.xxx`, `WalletRepository.shared.xxx`, `AuthService.shared.xxx`, etc.
- The designated initializer takes the concrete dependencies it actually uses (use-case protocols, repositories, configuration values), not the composition root itself.
- A convenience init may have `composition: PaymentsComposition = .shared` as a parameter with a default — the `.shared` appears only in the signature's default expression, never inside the type body. This still counts as "passed through constructor".
- For SwiftUI views that own `@StateObject` view-models, dependencies flow down from the parent view (which itself receives them via `@EnvironmentObject` or its own init). The view must not reach for `.shared` either.
- This makes types testable (mocks can be substituted), makes dependencies explicit at the call site, and decouples types from the composition root.

### Documentation
- Use `///` doc comments on all public interfaces.
- Document parameters, return values, and thrown errors.
- Use MARK comments to organize code sections. Do not add doc comments to private code unless the logic is non-obvious.

### Money & currency formatting
- **`CommonDomain.AmountFormatter` is the single source of truth for formatting monetary amounts.** **All new code that presents money must route through it.** Pre-existing hand-formatted sites (`PortfolioView`, `PortfolioCalculatorSheet`, `CheckoutSuccessView`, `PropertyDetailsModel`, `PropertyCardModel+API`, `CartItem`, and a handful of others) are scheduled for migration — do not add new ones, and prefer routing through `AmountFormatter` whenever you're already editing one of those files.
- **Never hand-format an amount.** Do not build a `NumberFormatter` inline, do not interpolate raw `Double`/`Int` values, and do not duplicate the grouping/decimal setup in a view or view model. Route every amount through `AmountFormatter`.
- The universal formatting rules `AmountFormatter` enforces, applied consistently regardless of device locale:
  - **Thousands** are grouped with commas (`,`) — e.g. `5,400`.
  - **Decimals** use a dot (`.`) as the separator.
  - **No spaces** anywhere inside an amount.
- The app is English-only at present (`knownRegions` trimmed to `en`/`Base`). Revisit these universal rules when localizations beyond English return — Arabic-Indic digits and European separators will conflict.
- For rendering an amount together with the dirham symbol, use the `CurrencyText` DesignSystem component. `CurrencyText` only accepts `Double`/`Int` (no `String` initializer) so the formatter stays the single entry point. **The dirham symbol color must always match the amount text color** — apply one color to the whole component; never color the symbol and the digits separately.
- If you need a format `AmountFormatter` doesn't expose (always-two-decimal receipts, signed refund amounts, etc.), **add a method to `AmountFormatter`** — don't bypass it inline.

---

## 5. Object Calisthenics

Apply these 9 rules to all **new** code:

1. **One level of indentation per method.** Extract helper methods to flatten nesting.
2. **Do not use the `else` keyword.** Use early returns, `guard`, or polymorphism.
3. **Wrap all primitives and strings** in meaningful types (Value Objects).
4. **Use first-class collections.** Wrap arrays/dictionaries in domain-specific types with behavior.
5. **One dot per line.** No long method chains. Assign intermediate results.
6. **Do not abbreviate names.** Full, descriptive identifiers.
7. **Keep entities small.** Target 50 lines per type, 10 files per directory.
8. **No classes with more than two instance variables.** Decompose into smaller types.
9. **No getters/setters.** Expose behavior, not data. Tell, don't ask.

These are aspirational standards. Existing code may not follow them. Do not refactor existing code to comply unless explicitly asked.

---

## 6. Working with Modules

### DesignSystem
- Contains all shared UI components: buttons (PrimaryButton, CircledButton, FilterButton), cards, text/typography, sliders, timelines, map annotations, bottom sheets, loaders, tooltips, disclaimers.
- Uses the **Blinker** custom font family (bundled in Resources/Fonts/).
- Depends on `SwiftUI-Tooltip` (v1.4.0).
- Assets are in `Assets.xcassets` organized by category (Colors, Icons, Images, Background, etc.).
- Always check DesignSystem components before creating new UI elements. Reuse existing components.

### Networking
- Wraps the Supabase Swift SDK (v2.36.0).
- Services: `AuthService` (sign up/in/out, OAuth, tokens), `DatabaseService` (CRUD, queries), `PropertiesService` (listings, filters, favorites, polygon areas), `EdgeFunctionsService` (investment calculations, business logic).
- Models in `Models/` directory: `PropertiesAPIResponse`, `PropertyDetailsAPIResponse`, `Property`, `Profile`, `Wallet`, `Favorite`, etc.
- Services are `@MainActor` singletons. When adding new service methods, follow the existing patterns: async/await, Codable models, typed error enums.
- `SupabaseClient.swift` initializes the shared Supabase client instance.

### Common
- Local SPM at `Common/`. Holds framework-free primitives that every other module can consume. Two dynamic library products so the same symbols aren't duplicated across feature frameworks:
  - **`CommonDomain`** — pure-Swift value objects with no framework dependency (`Amount`, `AmountFormatter`). Consumed by every `*Domain` target and by DesignSystem.
  - **`CommonDTO`** — Codable transport models that mirror the backend wire format (`MoneyValue`). Consumed by Networking and each `*Infrastructure` target so mappers convert directly without redeclaring shapes.
- **Dependency direction is one-way.** Every other module may depend on `Common`; `Common` depends on nothing in this repo and pulls in nothing beyond `Foundation`. Do not add UIKit, SwiftUI, or third-party imports here.
- Products are declared `type: .dynamic` and must be embedded in the Arvo target (Embed & Sign). Static products in other local SPMs must not be embedded.

### Payments
- Local SPM at `Payments/`. Two targets: `PaymentsDomain` (pure Swift, zero framework imports — entities, value objects, ports, use cases) and `PaymentsInfrastructure` (Tap Card SDK adapter via `TapCardSwiftUIView`, PassKit Apple Pay gateway, `ASWebAuthenticationSession`-based 3DS presenter, `NetworkClient`-backed repositories, reusable `PayWithNewCardSheet` and `PaymentMethodPicker` UI).
- Composition root lives in the Arvo target at `Arvo/Wallet/Composition/PaymentsComposition.swift`. ViewModels depend on use-case protocols only.
- Card UI is rendered by Tap's `TapCardView` — Arvo never reads PAN/CVV (PCI SAQ-A scope). Apple Pay tokens flow as raw `PKPaymentToken.paymentData` JSON to the backend (`DepositPaymentSource.applePay(tokenData:)`); the backend exchanges them server-to-server with Tap.
- Configuration loads from `Info.plist` only — `TapPublicKey`, `TapApplePayMerchantId`, `TapThreeDSCallbackScheme`. Missing keys crash at first use.

### Main App
- Imports the four local packages (`Common`, `Networking`, `DesignSystem`, `Payments`) plus: MapTilerSDK, GoogleSignIn, GoogleSignInSwift, IdensicMobileSDK.
- Feature flags defined in `Configuration/FeatureFlags.swift`.
- Map configuration in `Configuration/MapTilerConfig.swift`.
- Tap configuration in `Configuration/TapPaymentsConfig.swift`.

---

## 7. Pre-Implementation Workflow

Before writing code, follow these steps:

1. **Search for existing patterns.** Check shared libraries, utilities, and components in DesignSystem and Networking for reusable code. Do not duplicate what already exists.
2. **Find relevant models and types.** Review schemas, models, constants, and configuration files related to the feature.
3. **Check coding standards.** Confirm naming conventions, file structure, and formatting match the rest of the codebase.
4. **Outline your approach.** State the problem, summarize the solution, list files that will change. Get confirmation before making large or architectural changes.
5. **Respect existing architecture.** New code must integrate with the existing MVVM + Service Layer pattern unless explicitly migrating to Clean Architecture.
6. **Create specifications before implementation** for any non-trivial feature. Define clear requirements and acceptance criteria.
7. **Place files correctly.** New features get their own directory. Shared components go in DesignSystem. API code goes in Networking.

---

## 8. Testing Standards

### Current state
The project has minimal test coverage. Test infrastructure exists in DesignSystem (empty skeleton) but no meaningful tests are implemented yet.

### Standards for new tests
- Use **XCTest** framework.
- **Naming**: Test class `[ClassUnderTest]Tests`, methods `test_[method]_[scenario]_[expectedResult]`.
- **AAA pattern**: Every test has Arrange, Act, Assert sections separated by comments.
- **Mocking**: Create mocks for protocols, not concrete classes. Prefix with `Mock`. Use constructor injection to supply mocks.
- **Async testing**: Use `async` test methods or XCTest expectations with `waitForExpectations(timeout:)`.
- **Error path testing**: Always test failure cases. Use `XCTAssertThrowsError` to verify specific error types.

### Coverage targets
- Domain Layer: 100%
- Application Layer: 100%
- Interface Adapters: 90%+
- Infrastructure: Critical paths

### Test file placement
- DesignSystem tests: `DesignSystem/Tests/DesignSystemTests/`
- Networking tests: alongside the Networking package
- App tests: in the Arvo test target

---

## 9. Release Process

- **Semantic versioning**: MAJOR.MINOR.PATCH in Info.plist (`CFBundleShortVersionString`).
- **Build numbers**: Increment `CFBundleVersion` for every submission, even for the same version.
- **Git tags**: Annotated tags with `v` prefix (e.g., `v1.2.0`) and release notes.
- **Distribution**: TestFlight for internal and external beta testing, then App Store submission.

### Pre-release checklist
1. Test on all supported device types and iOS versions.
2. Verify all localized strings are present and correct.
3. Check app icons, launch screen, dark/light mode.
4. Verify privacy labels and legal disclosures are current.
5. Run against production API endpoints.
6. Confirm build is Release configuration, not Debug.

---

## 10. Error Recovery

When encountering cascading failures during implementation:

1. **Stop immediately.** Do not attempt more fixes that compound the problem.
2. **Retrace steps.** Sequence all changes made since the issue started, in reverse chronological order. For each: note errors seen, files changed (full paths), and what was changed.
3. **Attempt recovery.** If the working state can be restored, propose the specific steps and confirm before executing.
4. **If recovery fails**, provide: a complete log of changes, summary of failures, and the original prompt that triggered the issue.

---

## 11. Code Review Checklist

Before submitting code, verify:

- [ ] Follows Clean Architecture dependency direction (outer depends on inner)
- [ ] Adheres to DDD principles where applicable
- [ ] Satisfies Object Calisthenics rules (new code)
- [ ] Has required test coverage
- [ ] Public interfaces are documented
- [ ] No force-unwraps outside tests
- [ ] No retain cycles (weak self in closures)
- [ ] Uses existing DesignSystem components instead of custom UI
- [ ] All money amounts are formatted through `AmountFormatter` (no inline `NumberFormatter` or hand-formatting)
- [ ] Uses existing Networking models instead of duplicating
- [ ] File placement follows project structure conventions

---

## 12. Agentic Configuration & Anti-Hallucination

To ensure high efficiency and minimize hallucinations, agents must adhere to the following:

### 1. The Knowledge Registry (Single Source of Truth)
- **Always consult `PROJECT_MAP.md`** before implementing any new UI, Model, or Navigation logic.
- If a component or model is not in `PROJECT_MAP.md`, **do not assume its existence**. Use `/prepare` to verify.

### 2. Common Hallucination Pitfalls
- **Assuming Model availability**: Do not assume a Networking model exists just because it "should". Check `Networking/Sources/Networking/Models/`.
- **Inventing DesignSystem components**: Do not create custom UI if a component exists in `DesignSystem/Sources/DesignSystem/Components/`.
- **Guessing Navigation paths**: Do not guess enum cases for `NavigationPath`. Always check `Arvo/Arvo/Navigation/NavigationPaths.swift`.
- **Hallucinating API parameters**: Do not guess Supabase query parameters. Check the service implementation and model definitions.

### 3. Documentation-as-Code
- **Registry Maintenance**: Whenever a new component, model, or navigation case is added, the agent **must** update `PROJECT_MAP.md`.
- **Skill Updates**: When a skill's workflow changes, the `SKILL.md` must be updated to reflect the new "Prerequisite" or "Validation" requirements.
- **Self-Correction**: If an agent discovers a discrepancy between the code and `CLAUDE.md` or `PROJECT_MAP.md`, it must report it and propose a fix.


### Auto-invocable (Claude triggers when relevant)

| Skill | Purpose |
|---|---|
| `/prepare <topic>` | Researches the codebase for reusable components, models, patterns, and integration points. |
| `/review-code <file>` | Reviews a file against project standards with severity scoring. Bundled checklist in `checklist.md`. |
| `/debug <issue>` | Structured debugging with hypothesis testing. Bundled `common-issues.md` for Arvo-specific pitfalls. |

### User-invoked only (`disable-model-invocation: true`)

| Skill | Purpose |
|---|---|
| `/propose <feature>` | Solution outline without code changes. Architecture validation, pseudocode, risk assessment. |
| `/spec <feature>` | Specification with atomic requirements, acceptance criteria, and test plan. |
| `/new-feature <name>` | Scaffolds MVVM feature: View, ViewModel, Protocol, navigation. Bundled `templates.md`. |
| `/new-component <name>` | Creates DesignSystem component with public API and design tokens. Bundled `template.md`. |
| `/new-endpoint <name>` | Scaffolds a `RequestType`-conforming endpoint under `Networking/Sources/Networking/Core/Requests/` and the matching façade method on `EdgeFunctionsService`. Bundled `template.md` covers the seven common shapes (GET/POST/DELETE × with/without body / query / path params). |
| `/create-test <file>` | Generates XCTest files with AAA pattern and mocking. Bundled `patterns.md`. |
| `/figma-to-code <url>` | Converts Figma designs to SwiftUI via MCP. Bundled `component-map.md` for inventory. |
| `/fix-ui <url> <file>` | Fixes UI discrepancies between SwiftUI implementation and Figma design. Compares and corrects spacing, typography, colors, layout. |
| `/localize <feature>` | Manages localization strings across all 6 language files. |
| `/release <version>` | iOS release workflow: version bump, changelog, checklist, tagging. |
| `/recover` | Error recovery protocol for cascading failures. |
| `/migrate <module>` | Plans incremental Clean Architecture migration. |

### Built-in skills

| Skill | Purpose |
|---|---|
| `/simplify` | Reviews changed code for reuse, quality, and efficiency. |
| `/batch <instruction>` | Orchestrates large-scale parallel changes across the codebase. |

Skills are defined as `SKILL.md` files in `.claude/skills/<skill-name>/` directories. Add new skills by creating a new directory with a `SKILL.md` file containing YAML frontmatter (`name`, `description`) and markdown instructions.
