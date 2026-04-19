# Review Checklist

## Architecture (Critical)
- Dependencies point inward only
- ViewModels use protocol abstractions (`PropertiesViewModelProtocol` pattern)
- Services accessed via `.shared` singleton or injected
- No business logic in Views
- Navigation uses enum-based paths from `NavigationPaths.swift`

## Swift Standards (Critical)
- No force-unwraps (`!`) outside tests
- Optionals handled with `guard let` for early exits
- `async/await` for all async work, no completion handlers
- `@MainActor` on ViewModels/services publishing UI state
- `@Published` for observable state
- Typed error enums conforming to `Error` / `LocalizedError`

## Memory Management (Critical)
- `[weak self]` in closures outliving current scope
- `weak` for delegate references
- No `unowned` unless lifetime provably safe
- No retain cycles in `.sink` closures

## Object Calisthenics (Warning — new code only)
- One indent level per method
- No `else` — early returns, `guard`, polymorphism
- Primitives wrapped in Value Objects
- Collections wrapped in domain types
- One dot per line
- No abbreviations
- Types under 50 lines
- Max two instance variables per class
- Behavior over getters/setters

## Code Organization (Warning)
- `// MARK: -` sections (Properties, Lifecycle, Public, Private)
- Protocol conformances in separate extensions
- One primary type per file, filename matches type
- Correct directory placement

## Component Reuse (Warning)
- Uses DesignSystem components (PrimaryButton, TextInput, etc.)
- Uses Networking models, not duplicates
- Uses existing extensions (Color+DesignSystem, Font+DesignSystem)

## Documentation (Suggestion)
- `///` doc comments on public interfaces
- Parameters and thrown errors documented

## Naming (Suggestion)
- camelCase / UpperCamelCase conventions
- Booleans: `is`, `has`, `should` prefix
- Extensions: `TypeName+Feature.swift`
