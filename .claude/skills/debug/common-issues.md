# Common Arvo-Specific Issues

## Concurrency
- Missing `@MainActor` on ViewModel or service publishing UI state
- Missing `await` on async calls
- State updated from background thread (not wrapped in `MainActor.run`)
- Task cancelled but not handled

## State Management
- `@Published` property not triggering view update (value unchanged, struct vs class)
- `EnvironmentObject` not injected in view hierarchy
- Singleton state shared between views unexpectedly
- Combine `.sink` closure retaining `self`

## Navigation
- `NavigationPath` enum case missing `Hashable` conformance
- Missing `.navigationDestination` for a path case
- Navigation stack corruption from multiple pushes
- Tab switching not resetting navigation stack

## Networking
- Supabase response model mismatch (field names, types, optionals)
- Missing `CodingKeys` for snake_case API responses
- Auth token expired / not refreshed
- Edge function returning unexpected format

## DesignSystem
- Component expecting non-optional but receiving nil
- Blinker font not registered (check `FontRegistration.registerFonts()`)
- Asset missing from `Assets.xcassets`
- Color token not matching light/dark mode
